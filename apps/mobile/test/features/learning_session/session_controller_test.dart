import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/core/audio/recorder.dart';
import 'package:mobile/src/core/networking/mock_learning_api_client.dart';
import 'package:mobile/src/features/learning_session/learning_phase.dart';
import 'package:mobile/src/features/learning_session/session_controller.dart';

void main() {
  test(
    'completa grabación, transcripción mock y evaluación sin cambiar de API',
    () async {
      final recorder = _FakeRecorder();
      final controller = SessionController(
        phases: [demoLearningPhases.first],
        apiClient: const MockLearningApiClient(delay: Duration.zero),
        recorder: recorder,
        sessionId: 'session-test',
      );
      addTearDown(controller.dispose);

      await controller.initialize();
      expect(controller.status, LearningSessionStatus.ready);
      expect(controller.usingMock, isTrue);

      await controller.startRecording();
      expect(controller.status, LearningSessionStatus.recording);

      await controller.stopRecordingAndTranscribe();
      expect(controller.status, LearningSessionStatus.reviewing);
      expect(controller.transcript, contains('semilla dorada'));

      await controller.evaluateAnswer();
      expect(controller.status, LearningSessionStatus.feedback);
      expect(controller.canAdvance, isTrue);
      expect(controller.totalStars, 1);

      controller.advance();
      expect(controller.status, LearningSessionStatus.completed);
    },
  );
}

class _FakeRecorder implements AnswerRecorder {
  @override
  Future<void> cancel() async {}

  @override
  Future<void> dispose() async {}

  @override
  Future<void> start() async {}

  @override
  Future<String?> stop() async => 'fake-answer.m4a';
}
