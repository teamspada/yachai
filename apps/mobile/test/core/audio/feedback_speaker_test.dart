import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mobile/src/core/audio/feedback_speaker.dart';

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
}
