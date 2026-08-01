import '../../core/audio/recorder.dart';
import '../../core/networking/edge_api_client.dart';
import '../../core/networking/learning_api_client.dart';
import '../../core/networking/mock_learning_api_client.dart';

/// Dependencias por defecto de la sesión real.
///
/// `flutter run` conserva el modo mock. Para usar el edge local:
/// `--dart-define=YACHAI_API_MODE=edge` y, opcionalmente,
/// `--dart-define=YACHAI_EDGE_BASE_URL=http://<host>:8000`.
abstract final class LearningSessionBootstrap {
  static final LearningApiClient apiClient = _createApiClient();

  static AnswerRecorder createRecorder() => DeviceAnswerRecorder();

  static LearningApiClient _createApiClient() {
    const apiMode = String.fromEnvironment(
      'YACHAI_API_MODE',
      defaultValue: 'mock',
    );
    const edgeBaseUrl = String.fromEnvironment(
      'YACHAI_EDGE_BASE_URL',
      defaultValue: 'http://10.0.2.2:8000',
    );

    if (apiMode != 'edge') return const MockLearningApiClient();
    return FallbackLearningApiClient(
      EdgeApiClient(baseUrl: edgeBaseUrl),
      const MockLearningApiClient(),
    );
  }
}
