import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mobile/src/core/audio/feedback_speaker.dart';
import 'package:mobile/src/core/audio/native_tts_engine.dart';

class _RecordingClient extends http.BaseClient {
  _RecordingClient({this.statusCode = 200});

  final int statusCode;
  http.BaseRequest? request;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    this.request = request;
    return http.StreamedResponse(
      Stream<List<int>>.value(const [82, 73, 70, 70]),
      statusCode,
      request: request,
    );
  }
}

class _RecordingOutput implements AudioOutput {
  Uint8List? bytes;
  bool disposed = false;

  @override
  Future<void> play(Uint8List bytes) async {
    this.bytes = bytes;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

class _FakeTtsAdapter implements TtsPlatformAdapter {
  _FakeTtsAdapter({required this.voices});

  final List<Map<String, dynamic>> voices;
  TargetPlatform? configuredPlatform;
  String? language;
  Map<String, String>? voice;
  String? spokenText;
  bool? focus;
  int stopCount = 0;

  @override
  Future<void> configure({required TargetPlatform platform}) async {
    configuredPlatform = platform;
  }

  @override
  Future<List<Map<String, dynamic>>> getVoices() async => voices;

  @override
  Future<void> setLanguage(String language) async {
    this.language = language;
  }

  @override
  Future<void> setPitch(double pitch) async {}

  @override
  Future<void> setSpeechRate(double rate) async {}

  @override
  Future<void> setVoice(Map<String, String> voice) async {
    this.voice = voice;
  }

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<Object?> speak(String text, {required bool focus}) async {
    spokenText = text;
    this.focus = focus;
    return 1;
  }

  @override
  Future<void> stop() async {
    stopCount += 1;
  }
}

class _FakeSpeaker implements FeedbackSpeaker {
  _FakeSpeaker({this.error});

  final Object? error;
  int speakCount = 0;
  bool disposed = false;

  @override
  Future<void> speak(String text) async {
    speakCount += 1;
    if (error != null) throw error!;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
  }
}

void main() {
  test('calls /speak and plays the returned WAV', () async {
    final client = _RecordingClient();
    final output = _RecordingOutput();
    final speaker = EdgeFeedbackSpeaker(
      baseUrl: 'http://edge.local:8000/',
      httpClient: client,
      output: output,
    );

    await speaker.speak('¡Muy bien!');

    final request = client.request! as http.Request;
    expect(request.url.path, '/speak');
    expect(jsonDecode(request.body), {
      'text': '¡Muy bien!',
      'language': 'es',
      'voice': 'yachi-es',
      'speed': 1.0,
    });
    expect(output.bytes, Uint8List.fromList([82, 73, 70, 70]));

    await speaker.dispose();
    expect(output.disposed, isTrue);
  });

  test('reports a TTS error without trying to play audio', () async {
    final client = _RecordingClient(statusCode: 503);
    final output = _RecordingOutput();
    final speaker = EdgeFeedbackSpeaker(
      baseUrl: 'http://edge.local:8000',
      httpClient: client,
      output: output,
    );

    await expectLater(
      speaker.speak('Hola'),
      throwsA(isA<FeedbackSpeakerException>()),
    );
    expect(output.bytes, isNull);
    await speaker.dispose();
  });

  test('prefers an offline Peruvian Spanish voice on Android', () async {
    final adapter = _FakeTtsAdapter(
      voices: const [
        {'name': 'es-PE-network', 'locale': 'es-PE', 'network_required': true},
        {'name': 'es-ES-local', 'locale': 'es-ES', 'network_required': false},
        {'name': 'es-PE-local', 'locale': 'es_PE', 'network_required': 'false'},
      ],
    );
    final engine = FlutterNativeTtsEngine(
      adapter: adapter,
      platform: TargetPlatform.android,
      isWeb: false,
    );

    await engine.speak('¡Excelente!');

    expect(adapter.configuredPlatform, TargetPlatform.android);
    expect(adapter.language, 'es_PE');
    expect(adapter.voice, {'name': 'es-PE-local', 'locale': 'es_PE'});
    expect(adapter.spokenText, '¡Excelente!');
    expect(adapter.focus, isTrue);
  });

  test('rejects Android voices that require a network connection', () async {
    final adapter = _FakeTtsAdapter(
      voices: const [
        {'name': 'es-PE-network', 'locale': 'es-PE', 'network_required': 1},
      ],
    );
    final engine = FlutterNativeTtsEngine(
      adapter: adapter,
      platform: TargetPlatform.android,
      isWeb: false,
    );

    await expectLater(
      engine.speak('Hola'),
      throwsA(isA<NativeTtsUnavailableException>()),
    );
    expect(adapter.spokenText, isNull);
  });

  test(
    'uses the iOS voice identifier and does not request Android focus',
    () async {
      final adapter = _FakeTtsAdapter(
        voices: const [
          {
            'identifier': 'com.apple.voice.compact.es-MX.Paulina',
            'name': 'Paulina',
            'locale': 'es-MX',
          },
        ],
      );
      final engine = FlutterNativeTtsEngine(
        adapter: adapter,
        platform: TargetPlatform.iOS,
        isWeb: false,
      );

      await engine.speak('Hola');

      expect(adapter.configuredPlatform, TargetPlatform.iOS);
      expect(adapter.voice, {
        'identifier': 'com.apple.voice.compact.es-MX.Paulina',
      });
      expect(adapter.focus, isFalse);
    },
  );

  test('uses the edge speaker only when native TTS fails', () async {
    final native = _FakeSpeaker(error: StateError('TTS unavailable'));
    final edge = _FakeSpeaker();
    final speaker = FallbackFeedbackSpeaker(primary: native, fallback: edge);

    await speaker.speak('Sigue intentando');

    expect(native.speakCount, 1);
    expect(edge.speakCount, 1);
    await speaker.dispose();
    expect(native.disposed, isTrue);
    expect(edge.disposed, isTrue);
  });

  test('does not call the edge when native TTS succeeds', () async {
    final native = _FakeSpeaker();
    final edge = _FakeSpeaker();
    final speaker = FallbackFeedbackSpeaker(primary: native, fallback: edge);

    await speaker.speak('Muy bien');

    expect(native.speakCount, 1);
    expect(edge.speakCount, 0);
  });
}
