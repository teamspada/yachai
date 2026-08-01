import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/src/core/networking/edge_api_client.dart';
import 'package:mobile/src/core/networking/learning_api_client.dart';
import 'package:mobile/src/core/networking/mock_learning_api_client.dart';
import 'package:mobile/src/features/learning_session/evaluation_model.dart';

void main() {
  group('EdgeApiClient', () {
    test('usa la URL base versionada y valida health', () async {
      final client = EdgeApiClient(
        baseUrl: 'http://edge.local:8000/api/v1/',
        httpClient: MockClient((request) async {
          expect(request.url.path, '/api/v1/health');
          return http.Response(jsonEncode(_healthJson()), 200);
        }),
      );

      final result = await client.health();

      expect(result.data.readyForLearning, isTrue);
      expect(result.data.ttsAvailable, isFalse);
    });

    test('envía audio como multipart con los nombres del contrato', () async {
      final file = File(
        '${Directory.systemTemp.path}/yachai_test_${DateTime.now().microsecondsSinceEpoch}.m4a',
      );
      await file.writeAsBytes([0, 1, 2, 3]);
      addTearDown(() async {
        if (await file.exists()) await file.delete();
      });

      final client = EdgeApiClient(
        baseUrl: 'http://edge.local:8000',
        httpClient: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/transcribe');
          expect(
            request.headers['content-type'],
            startsWith('multipart/form-data'),
          );
          final body = utf8.decode(request.bodyBytes, allowMalformed: true);
          expect(body, contains('name="audio"'));
          expect(body, contains('name="language"'));
          expect(body, contains('name="phase_id"'));
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'text': 'Nina encontró una semilla.',
                'language': 'es',
                'backend': 'faster-whisper',
                'model': 'small',
                'duration_ms': 900,
              }),
            ),
            200,
            headers: const {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );

      final result = await client.transcribe(
        audioPath: file.path,
        phaseId: 'fase_01',
      );

      expect(result.data.text, contains('semilla'));
    });

    test('serializa evaluate en snake_case y valida la respuesta', () async {
      final client = EdgeApiClient(
        baseUrl: 'http://edge.local:8000',
        httpClient: MockClient((request) async {
          expect(request.url.path, '/evaluate');
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['session_id'], 'session-test');
          expect(body['student_answer'], 'Una semilla dorada.');
          expect(body, isNot(contains('studentAnswer')));
          return http.Response.bytes(
            utf8.encode(jsonEncode(_evaluationJson())),
            200,
            headers: const {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );

      final result = await client.evaluate(_evaluationRequest());

      expect(result.data.comprehensionLevel, ComprehensionLevel.correct);
      expect(result.data.progression.canAdvance, isTrue);
    });

    test('activa mocks cuando el edge no está disponible', () async {
      var edgeAttempts = 0;
      final edge = EdgeApiClient(
        baseUrl: 'http://edge.local:8000',
        httpClient: MockClient((request) async {
          edgeAttempts += 1;
          throw http.ClientException('Sin conexión local', request.url);
        }),
      );
      final client = FallbackLearningApiClient(
        edge,
        const MockLearningApiClient(delay: Duration.zero),
      );

      final health = await client.health();
      final transcription = await client.transcribe(
        audioPath: 'fake-answer.m4a',
        phaseId: 'bosque_magico_nivel_01_fase_01',
      );

      expect(health.source, ApiSource.mock);
      expect(health.notice, contains('modo práctica'));
      expect(transcription.source, ApiSource.mock);
      expect(client.isMockActive, isTrue);
      expect(
        edgeAttempts,
        1,
        reason: 'El fallback queda activo durante la sesión',
      );
    });
  });
}

Map<String, dynamic> _healthJson() => {
  'status': 'ok',
  'service': 'yachai-edge',
  'api_version': 'v1',
  'capabilities': {
    'gemma': {'available': true, 'model': 'gemma4:e4b'},
    'stt': {'available': true, 'backend': 'faster-whisper'},
    'tts': {'available': false, 'backend': 'piper'},
  },
};

EvaluationRequest _evaluationRequest() => const EvaluationRequest(
  sessionId: 'session-test',
  worldId: 'bosque_magico',
  levelId: 'nivel_01',
  phaseId: 'fase_01',
  grade: 4,
  reading: 'Nina encontró una semilla dorada.',
  question: '¿Qué encontró Nina?',
  expectedAnswer: 'Encontró una semilla dorada.',
  evaluationCriteria: ['Menciona la semilla.'],
  studentAnswer: 'Una semilla dorada.',
  attempt: 1,
);

Map<String, dynamic> _evaluationJson() => {
  'evaluation_id': 'evaluation-001',
  'session_id': 'session-test',
  'world_id': 'bosque_magico',
  'level_id': 'nivel_01',
  'phase_id': 'fase_01',
  'comprehension_level': 'correct',
  'evidence': 'Reconoció la idea principal.',
  'feedback': '¡Muy bien!',
  'next_question': null,
  'show_answer': false,
  'progression': {'phase_completed': true, 'can_advance': true},
  'reward': {'stars_awarded': 1, 'points_awarded': 10},
  'model': 'gemma4:e4b',
};
