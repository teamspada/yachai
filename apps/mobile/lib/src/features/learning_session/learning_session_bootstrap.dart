import '../../core/audio/feedback_speaker.dart';
import '../../core/audio/native_tts_engine.dart';
import '../../core/audio/recorder.dart';
import '../../core/networking/edge_api_client.dart';
import '../../core/networking/edge_server_settings.dart';
import '../../core/networking/learning_api_client.dart';
import '../../core/networking/mock_learning_api_client.dart';

/// Dependencias por defecto de la sesión real.
///
/// `flutter run` usa el edge local por defecto. Para practicar sin servidor:
/// `--dart-define=YACHAI_API_MODE=mock`.
abstract final class LearningSessionBootstrap {
  static final _settingsStore = EdgeServerSettingsStore();
  static String _edgeBaseUrl = EdgeServerSettingsStore.defaultBaseUrl;

  static String get edgeBaseUrl => _edgeBaseUrl;

  static String get defaultEdgeBaseUrl =>
      EdgeServerSettingsStore.defaultBaseUrl;

  static Future<void> loadSavedSettings() async {
    _edgeBaseUrl = await _settingsStore.loadBaseUrl();
  }

  static Future<void> saveEdgeBaseUrl(String value) async {
    await _settingsStore.saveBaseUrl(value);
    _edgeBaseUrl = EdgeServerSettingsStore.normalizeBaseUrl(value);
  }

  static Future<void> resetEdgeBaseUrl() async {
    await _settingsStore.reset();
    _edgeBaseUrl = EdgeServerSettingsStore.defaultBaseUrl;
  }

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

  static LearningApiClient createApiClient() {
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
}
