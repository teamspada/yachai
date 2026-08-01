import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:http/http.dart' as http;

import 'native_tts_engine.dart';

abstract interface class FeedbackSpeaker {
  Future<void> speak(String text);

  Future<void> dispose();
}

class NoopFeedbackSpeaker implements FeedbackSpeaker {
  const NoopFeedbackSpeaker();

  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> dispose() async {}
}

class FeedbackSpeakerException implements Exception {
  const FeedbackSpeakerException(this.message);

  final String message;

  @override
  String toString() => message;
}

class NativeFeedbackSpeaker implements FeedbackSpeaker {
  NativeFeedbackSpeaker({NativeTtsEngine? engine})
    : _engine = engine ?? FlutterNativeTtsEngine();

  final NativeTtsEngine _engine;

  @override
  Future<void> speak(String text) => _engine.speak(text);

  @override
  Future<void> dispose() => _engine.dispose();
}

class FallbackFeedbackSpeaker implements FeedbackSpeaker {
  FallbackFeedbackSpeaker({required this.primary, required this.fallback});

  final FeedbackSpeaker primary;
  final FeedbackSpeaker fallback;

  @override
  Future<void> speak(String text) async {
    try {
      await primary.speak(text);
    } catch (_) {
      await fallback.speak(text);
    }
  }

  @override
  Future<void> dispose() async {
    Object? primaryError;
    try {
      await primary.dispose();
    } catch (error) {
      primaryError = error;
    }
    await fallback.dispose();
    if (primaryError != null) throw primaryError;
  }
}

abstract interface class AudioOutput {
  Future<void> play(Uint8List bytes);

  Future<void> dispose();
}

class AudioPlayerOutput implements AudioOutput {
  AudioPlayerOutput({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  @override
  Future<void> play(Uint8List bytes) async {
    await _player.stop();
    await _player.setReleaseMode(ReleaseMode.stop);
    await _player.play(BytesSource(bytes, mimeType: 'audio/wav'));
  }

  @override
  Future<void> dispose() => _player.dispose();
}

class EdgeFeedbackSpeaker implements FeedbackSpeaker {
  EdgeFeedbackSpeaker({
    required String baseUrl,
    this.language = 'es',
    this.voice = 'yachi-es',
    this.speed = 1.0,
    this.timeout = const Duration(seconds: 30),
    http.Client? httpClient,
    AudioOutput? output,
  }) : _baseUrl = baseUrl.replaceFirst(RegExp(r'/$'), ''),
       _httpClient = httpClient ?? http.Client(),
       _output = output ?? AudioPlayerOutput();

  final String _baseUrl;
  final http.Client _httpClient;
  final AudioOutput _output;
  final String language;
  final String voice;
  final double speed;
  final Duration timeout;
  bool _disposed = false;

  @override
  Future<void> speak(String text) async {
    if (_disposed || text.trim().isEmpty) return;

    late final http.Response response;
    try {
      response = await _httpClient
          .post(
            Uri.parse('$_baseUrl/speak'),
            headers: const {'Content-Type': 'application/json; charset=utf-8'},
            body: jsonEncode({
              'text': text,
              'language': language,
              'voice': voice,
              'speed': speed,
            }),
          )
          .timeout(timeout);
    } on TimeoutException {
      throw const FeedbackSpeakerException(
        'El servidor de voz tardó demasiado en responder.',
      );
    } on http.ClientException catch (error) {
      throw FeedbackSpeakerException(error.message);
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw FeedbackSpeakerException(
        'El servidor de voz respondió con HTTP ${response.statusCode}.',
      );
    }

    await _output.play(response.bodyBytes);
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _output.dispose();
    _httpClient.close();
  }
}
