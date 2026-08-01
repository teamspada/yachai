import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/audio/feedback_speaker.dart';
import '../../core/audio/recorder.dart';
import '../../core/networking/learning_api_client.dart';
import 'evaluation_model.dart';
import 'learning_phase.dart';

enum LearningSessionStatus {
  checkingBackend,
  ready,
  recording,
  transcribing,
  reviewing,
  evaluating,
  feedback,
  completed,
}

class SessionController extends ChangeNotifier {
  SessionController({
    required List<LearningPhase> phases,
    required this.apiClient,
    required this.recorder,
    this.speaker = const NoopFeedbackSpeaker(),
    String? sessionId,
  }) : assert(phases.isNotEmpty),
       _phases = List.unmodifiable(phases),
       sessionId =
           sessionId ??
           'session-${DateTime.now().millisecondsSinceEpoch.toString()}' {
    _currentQuestion = _phases.first.question;
  }

  final List<LearningPhase> _phases;
  final LearningApiClient apiClient;
  final AnswerRecorder recorder;
  final FeedbackSpeaker speaker;
  final String sessionId;

  LearningSessionStatus status = LearningSessionStatus.checkingBackend;
  int currentPhaseIndex = 0;
  int attempt = 1;
  int recordedSeconds = 0;
  int totalStars = 0;
  int totalPoints = 0;
  String transcript = '';
  String? errorMessage;
  String? backendNotice;
  EvaluationResponse? evaluation;
  bool usingMock = false;

  Timer? _recordingTimer;
  bool _disposed = false;
  late String _currentQuestion;

  LearningPhase get currentPhase => _phases[currentPhaseIndex];
  int get phaseCount => _phases.length;
  String get currentQuestion => _currentQuestion;
  double get progress => (currentPhaseIndex + 1) / phaseCount;
  bool get isLastPhase => currentPhaseIndex == phaseCount - 1;
  bool get canAdvance => evaluation?.progression.canAdvance ?? false;

  Future<void> initialize() => _checkBackend();

  Future<void> retryEdge() async {
    apiClient.retryEdge();
    await _checkBackend();
  }

  Future<void> _checkBackend() async {
    status = LearningSessionStatus.checkingBackend;
    errorMessage = null;
    _notify();
    try {
      final result = await apiClient.health();
      _applySource(result);
      status = LearningSessionStatus.ready;
    } catch (error) {
      status = LearningSessionStatus.ready;
      errorMessage = _friendlyMessage(error);
    }
    _notify();
  }

  Future<void> startRecording() async {
    if (status == LearningSessionStatus.recording ||
        status == LearningSessionStatus.transcribing ||
        status == LearningSessionStatus.evaluating ||
        canAdvance) {
      return;
    }

    errorMessage = null;
    transcript = '';
    evaluation = null;
    recordedSeconds = 0;
    try {
      await recorder.start();
      status = LearningSessionStatus.recording;
      _startRecordingTimer();
    } catch (error) {
      status = LearningSessionStatus.ready;
      errorMessage = _friendlyMessage(error);
    }
    _notify();
  }

  Future<void> stopRecordingAndTranscribe() async {
    if (status != LearningSessionStatus.recording) return;
    _recordingTimer?.cancel();
    status = LearningSessionStatus.transcribing;
    errorMessage = null;
    _notify();

    try {
      final audioPath = await recorder.stop();
      if (audioPath == null || audioPath.trim().isEmpty) {
        throw const AnswerRecorderException(
          'La grabación quedó vacía. Inténtalo otra vez y habla cerca del micrófono.',
        );
      }
      final result = await apiClient.transcribe(
        audioPath: audioPath,
        phaseId: currentPhase.id,
      );
      _applySource(result);
      transcript = result.data.text;
      status = LearningSessionStatus.reviewing;
    } catch (error) {
      status = LearningSessionStatus.ready;
      errorMessage = _friendlyMessage(error);
    }
    _notify();
  }

  Future<void> cancelRecording() async {
    if (status != LearningSessionStatus.recording) return;
    _recordingTimer?.cancel();
    await recorder.cancel();
    status = LearningSessionStatus.ready;
    recordedSeconds = 0;
    _notify();
  }

  void updateTranscript(String value) {
    transcript = value;
    if (errorMessage != null && value.trim().isNotEmpty) {
      errorMessage = null;
      _notify();
    }
  }

  Future<void> evaluateAnswer() async {
    final answer = transcript.trim();
    if (answer.isEmpty) {
      errorMessage = 'Revisa la transcripción o escribe tu respuesta primero.';
      _notify();
      return;
    }
    if (status == LearningSessionStatus.evaluating) return;

    status = LearningSessionStatus.evaluating;
    errorMessage = null;
    _notify();
    final phase = currentPhase;
    final request = EvaluationRequest(
      sessionId: sessionId,
      worldId: phase.worldId,
      levelId: phase.levelId,
      phaseId: phase.id,
      grade: phase.grade,
      reading: phase.paragraph,
      question: _currentQuestion,
      expectedAnswer: phase.expectedAnswer,
      evaluationCriteria: phase.evaluationCriteria,
      studentAnswer: answer,
      attempt: attempt,
    );

    try {
      final result = await apiClient.evaluate(request);
      _applySource(result);
      evaluation = result.data;
      totalStars += result.data.reward.starsAwarded;
      totalPoints += result.data.reward.pointsAwarded;
      status = LearningSessionStatus.feedback;
      if (!result.data.progression.canAdvance) {
        attempt += 1;
        _currentQuestion = result.data.nextQuestion ?? phase.question;
      }
      unawaited(_speakSafely(result.data.feedback));
    } catch (error) {
      status = LearningSessionStatus.reviewing;
      errorMessage = _friendlyMessage(error);
    }
    _notify();
  }

  void advance() {
    if (!canAdvance) return;
    if (isLastPhase) {
      status = LearningSessionStatus.completed;
      _notify();
      return;
    }

    currentPhaseIndex += 1;
    attempt = 1;
    recordedSeconds = 0;
    transcript = '';
    evaluation = null;
    errorMessage = null;
    _currentQuestion = currentPhase.question;
    status = LearningSessionStatus.ready;
    _notify();
  }

  void restart() {
    currentPhaseIndex = 0;
    attempt = 1;
    recordedSeconds = 0;
    totalStars = 0;
    totalPoints = 0;
    transcript = '';
    evaluation = null;
    errorMessage = null;
    _currentQuestion = currentPhase.question;
    status = LearningSessionStatus.ready;
    _notify();
  }

  void _startRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      recordedSeconds += 1;
      _notify();
      if (recordedSeconds >= 60) {
        timer.cancel();
        unawaited(stopRecordingAndTranscribe());
      }
    });
  }

  void _applySource<T>(ApiResult<T> result) {
    usingMock = result.source == ApiSource.mock;
    backendNotice =
        result.notice ??
        (usingMock
            ? 'Modo práctica: estás usando respuestas de ejemplo.'
            : null);
  }

  String _friendlyMessage(Object error) {
    if (error is AnswerRecorderException) return error.message;
    if (error is EdgeApiException) {
      return switch (error.kind) {
        EdgeFailureKind.invalidAudio =>
          'No pudimos entender ese audio. Graba tu respuesta otra vez.',
        EdgeFailureKind.timeout =>
          'El servidor está tardando más de lo esperado. Puedes reintentar.',
        EdgeFailureKind.unavailable =>
          'El servidor local no está disponible. Revisa la conexión e inténtalo otra vez.',
        EdgeFailureKind.invalidResponse =>
          'Recibimos una respuesta incompleta del servidor. Inténtalo otra vez.',
        EdgeFailureKind.invalidRequest =>
          'La respuesta no pudo enviarse. Revisa el texto e inténtalo otra vez.',
        EdgeFailureKind.unknown =>
          'Algo salió mal en el servidor local. Inténtalo otra vez.',
      };
    }
    return 'No pudimos completar este paso. Inténtalo otra vez.';
  }

  Future<void> _speakSafely(String feedback) async {
    try {
      await speaker.speak(feedback);
    } catch (_) {
      // El TTS es opcional: el feedback textual siempre permanece disponible.
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _recordingTimer?.cancel();
    unawaited(recorder.dispose());
    unawaited(speaker.dispose());
    super.dispose();
  }
}
