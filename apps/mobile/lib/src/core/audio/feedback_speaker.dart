/// Punto de integración para el TTS de Paul.
///
/// Su implementación podrá llamar a `/speak` y reproducir el WAV sin que la
/// experiencia de aprendizaje dependa de que TTS esté disponible.
abstract interface class FeedbackSpeaker {
  Future<void> speak(String text);
}

class NoopFeedbackSpeaker implements FeedbackSpeaker {
  const NoopFeedbackSpeaker();

  @override
  Future<void> speak(String text) async {}
}
