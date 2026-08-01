import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../features/learning_session/evaluation_model.dart';
import 'learning_api_client.dart';

class EdgeApiClient implements LearningApiClient {
  EdgeApiClient({
    required String baseUrl,
    http.Client? httpClient,
    this.healthTimeout = const Duration(seconds: 5),
    this.transcriptionTimeout = const Duration(seconds: 35),
    this.evaluationTimeout = const Duration(seconds: 60),
  }) : _baseUrl = baseUrl.replaceFirst(RegExp(r'/$'), ''),
       _httpClient = httpClient ?? http.Client();

  final String _baseUrl;
  final http.Client _httpClient;
  final Duration healthTimeout;
  final Duration transcriptionTimeout;
  final Duration evaluationTimeout;

  @override
  bool get isMockActive => false;

  @override
  bool get supportsEdgeRetry => false;

  @override
  Future<ApiResult<EdgeHealth>> health() async {
    final response = await _guardRequest(
      () => _httpClient.get(_uri('health')).timeout(healthTimeout),
    );
    final health = EdgeHealth.fromJson(_decodeObject(response));
    if (!health.readyForLearning) {
      throw const EdgeApiException(
        kind: EdgeFailureKind.unavailable,
        code: 'EDGE_NOT_READY',
        message: 'El edge todavía no tiene STT y Gemma disponibles.',
        retryable: true,
      );
    }
    return ApiResult(data: health, source: ApiSource.edge);
  }

  @override
  Future<ApiResult<TranscriptionResponse>> transcribe({
    required String audioPath,
    required String phaseId,
    String language = 'es',
  }) async {
    final request = http.MultipartRequest('POST', _uri('transcribe'))
      ..fields['language'] = language
      ..fields['phase_id'] = phaseId
      ..files.add(await http.MultipartFile.fromPath('audio', audioPath));

    final streamed = await _guardStreamRequest(
      () => _httpClient.send(request).timeout(transcriptionTimeout),
    );
    final response = await http.Response.fromStream(streamed);
    _throwForStatus(response);

    try {
      final transcription = TranscriptionResponse.fromJson(
        _decodeObject(response),
      );
      return ApiResult(data: transcription, source: ApiSource.edge);
    } on FormatException catch (error) {
      throw EdgeApiException(
        kind: EdgeFailureKind.invalidResponse,
        code: 'INVALID_STT_RESPONSE',
        message: error.message,
      );
    }
  }

  @override
  Future<ApiResult<EvaluationResponse>> evaluate(
    EvaluationRequest request,
  ) async {
    final response = await _guardRequest(
      () => _httpClient
          .post(
            _uri('evaluate'),
            headers: const {'Content-Type': 'application/json; charset=utf-8'},
            body: jsonEncode(request.toJson()),
          )
          .timeout(evaluationTimeout),
    );

    try {
      final evaluation = EvaluationResponse.fromJson(_decodeObject(response));
      return ApiResult(data: evaluation, source: ApiSource.edge);
    } on FormatException catch (error) {
      throw EdgeApiException(
        kind: EdgeFailureKind.invalidResponse,
        code: 'MODEL_INVALID_RESPONSE',
        message: error.message,
      );
    }
  }

  Uri _uri(String path) => Uri.parse('$_baseUrl/$path');

  Future<http.Response> _guardRequest(
    Future<http.Response> Function() request,
  ) async {
    try {
      final response = await request();
      _throwForStatus(response);
      return response;
    } on TimeoutException {
      throw const EdgeApiException(
        kind: EdgeFailureKind.timeout,
        code: 'MODEL_TIMEOUT',
        message: 'El servidor local tardó demasiado en responder.',
        retryable: true,
      );
    } on http.ClientException catch (error) {
      throw EdgeApiException(
        kind: EdgeFailureKind.unavailable,
        code: 'EDGE_UNAVAILABLE',
        message: error.message,
        retryable: true,
      );
    }
  }

  Future<http.StreamedResponse> _guardStreamRequest(
    Future<http.StreamedResponse> Function() request,
  ) async {
    try {
      final response = await request();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final body = await response.stream.bytesToString();
        _throwForStatus(http.Response(body, response.statusCode));
      }
      return response;
    } on TimeoutException {
      throw const EdgeApiException(
        kind: EdgeFailureKind.timeout,
        code: 'MODEL_TIMEOUT',
        message: 'La transcripción tardó demasiado en responder.',
        retryable: true,
      );
    } on http.ClientException catch (error) {
      throw EdgeApiException(
        kind: EdgeFailureKind.unavailable,
        code: 'EDGE_UNAVAILABLE',
        message: error.message,
        retryable: true,
      );
    }
  }

  Map<String, dynamic> _decodeObject(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('La respuesta debe ser un objeto JSON');
      }
      return decoded;
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('El edge devolvió JSON inválido');
    }
  }

  void _throwForStatus(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;

    String? code;
    String message = 'El servidor local no pudo completar la solicitud.';
    var retryable = response.statusCode >= 500;
    try {
      final body = _decodeObject(response);
      final error = body['error'];
      if (error is Map<String, dynamic>) {
        code = error['code'] as String?;
        message = error['message'] as String? ?? message;
        retryable = error['retryable'] as bool? ?? retryable;
      }
    } catch (_) {
      // Conserva un mensaje seguro cuando el error no sigue el contrato.
    }

    final kind = switch (code) {
      'INVALID_AUDIO' || 'AUDIO_TOO_LARGE' => EdgeFailureKind.invalidAudio,
      'INVALID_REQUEST' || 'VALIDATION_ERROR' => EdgeFailureKind.invalidRequest,
      'STT_UNAVAILABLE' || 'GEMMA_UNAVAILABLE' => EdgeFailureKind.unavailable,
      'MODEL_TIMEOUT' => EdgeFailureKind.timeout,
      'MODEL_INVALID_RESPONSE' => EdgeFailureKind.invalidResponse,
      _ when response.statusCode == 503 => EdgeFailureKind.unavailable,
      _ when response.statusCode == 504 => EdgeFailureKind.timeout,
      _ => EdgeFailureKind.unknown,
    };

    throw EdgeApiException(
      kind: kind,
      code: code,
      message: message,
      retryable: retryable,
      statusCode: response.statusCode,
    );
  }

  @override
  void retryEdge() {}
}
