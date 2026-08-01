import '../../features/learning_session/evaluation_model.dart';

enum ApiSource { edge, mock }

class ApiResult<T> {
  const ApiResult({required this.data, required this.source, this.notice});

  final T data;
  final ApiSource source;
  final String? notice;
}

class EdgeHealth {
  const EdgeHealth({
    required this.status,
    required this.service,
    required this.apiVersion,
    required this.gemmaAvailable,
    required this.sttAvailable,
    required this.ttsAvailable,
  });

  final String status;
  final String service;
  final String apiVersion;
  final bool gemmaAvailable;
  final bool sttAvailable;
  final bool ttsAvailable;

  bool get readyForLearning =>
      status.toLowerCase() == 'ok' && gemmaAvailable && sttAvailable;

  factory EdgeHealth.fromJson(Map<String, dynamic> json) {
    final capabilities = _mapOrEmpty(json['capabilities']);
    final gemma = _mapOrEmpty(capabilities['gemma']);
    final stt = _mapOrEmpty(capabilities['stt']);
    final tts = _mapOrEmpty(capabilities['tts']);

    return EdgeHealth(
      status: _nonEmptyString(json, 'status'),
      service: json['service'] is String
          ? json['service'] as String
          : 'yachai-edge',
      apiVersion: json['api_version'] is String
          ? json['api_version'] as String
          : 'unversioned',
      gemmaAvailable: gemma['available'] == true,
      sttAvailable: stt['available'] == true,
      ttsAvailable: tts['available'] == true,
    );
  }
}

class TranscriptionResponse {
  const TranscriptionResponse({
    required this.text,
    required this.language,
    required this.backend,
    required this.model,
    required this.durationMs,
  });

  final String text;
  final String language;
  final String backend;
  final String model;
  final int durationMs;

  factory TranscriptionResponse.fromJson(Map<String, dynamic> json) {
    final duration = json['duration_ms'];
    if (duration is! int || duration < 0) {
      throw const FormatException('duration_ms debe ser un entero positivo');
    }

    return TranscriptionResponse(
      text: _nonEmptyString(json, 'text'),
      language: _nonEmptyString(json, 'language'),
      backend: _nonEmptyString(json, 'backend'),
      model: _nonEmptyString(json, 'model'),
      durationMs: duration,
    );
  }
}

enum EdgeFailureKind {
  invalidRequest,
  invalidAudio,
  unavailable,
  timeout,
  invalidResponse,
  unknown,
}

class EdgeApiException implements Exception {
  const EdgeApiException({
    required this.kind,
    required this.message,
    this.code,
    this.retryable = false,
    this.statusCode,
  });

  final EdgeFailureKind kind;
  final String message;
  final String? code;
  final bool retryable;
  final int? statusCode;

  bool get allowsMockFallback =>
      kind == EdgeFailureKind.unavailable || kind == EdgeFailureKind.timeout;

  @override
  String toString() => 'EdgeApiException($code, $message)';
}

abstract interface class LearningApiClient {
  bool get isMockActive;
  bool get supportsEdgeRetry;

  Future<ApiResult<EdgeHealth>> health();

  Future<ApiResult<TranscriptionResponse>> transcribe({
    required String audioPath,
    required String phaseId,
    String language = 'es',
  });

  Future<ApiResult<EvaluationResponse>> evaluate(EvaluationRequest request);

  /// Permite que la UI vuelva a intentar el edge después de un fallback.
  void retryEdge();
}

String _nonEmptyString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('$key debe ser un texto no vacío');
  }
  return value;
}

Map<String, dynamic> _mapOrEmpty(Object? value) {
  return value is Map<String, dynamic> ? value : const {};
}
