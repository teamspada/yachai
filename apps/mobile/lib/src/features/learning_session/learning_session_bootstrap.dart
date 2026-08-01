import '../../core/audio/feedback_speaker.dart';
import '../../core/audio/native_tts_engine.dart';
import '../../core/audio/recorder.dart';
import '../../core/networking/edge_api_client.dart';
import '../../core/networking/learning_api_client.dart';
import '../../core/networking/mock_learning_api_client.dart';

/// Dependencias por defecto de la sesión real.
///
/// `flutter run` usa el edge local por defecto. Para practicar sin servidor:
/// `--dart-define=YACHAI_API_MODE=mock`.
abstract final class LearningSessionBootstrap {
  static final LearningApiClient apiClient = _createApiClient();

  static AnswerRecorder createRecorder() => DeviceAnswerRecorder();

  static FeedbackSpeaker createSpeaker() {
    final nativeSpeaker = NativeFeedbackSpeaker(
      engine: FlutterNativeTtsEngine(),
    );
    if (apiMode != 'edge') return nativeSpeaker;
    return FallbackFeedbackSpeaker(
      primary: nativeSpeaker,
      fallback: EdgeFeedbackSpeaker(baseUrl: edgeBaseUrl),
    );
  }

  static LearningApiClient _createApiClient() {
    if (apiMode != 'edge') return const MockLearningApiClient();
    return FallbackLearningApiClient(
      EdgeApiClient(baseUrl: edgeBaseUrl),
      const MockLearningApiClient(),
    );
  }

  static const apiMode = String.fromEnvironment(
    'YACHAI_API_MODE',
    defaultValue: 'edge',
  );

  static const edgeBaseUrl = String.fromEnvironment(
    'YACHAI_EDGE_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );
}
