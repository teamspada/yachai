import '../../features/learning_session/evaluation_model.dart';
import 'learning_api_client.dart';

class MockLearningApiClient implements LearningApiClient {
  const MockLearningApiClient({this.delay = const Duration(milliseconds: 650)});

  final Duration delay;

  @override
  bool get isMockActive => true;

  @override
  bool get supportsEdgeRetry => false;

  @override
  Future<ApiResult<EdgeHealth>> health() async {
    await Future<void>.delayed(delay);
    return const ApiResult(
      data: EdgeHealth(
        status: 'ok',
        service: 'yachai-mock',
        apiVersion: 'v1',
        gemmaAvailable: true,
        sttAvailable: true,
        ttsAvailable: false,
      ),
      source: ApiSource.mock,
    );
  }

  @override
  Future<ApiResult<TranscriptionResponse>> transcribe({
    required String audioPath,
    required String phaseId,
    String language = 'es',
  }) async {
    await Future<void>.delayed(delay);
    final text = switch (phaseId) {
      'bosque_magico_nivel_01_fase_01' =>
        'Nina encontró una semilla dorada entre las hojas.',
      'bosque_magico_nivel_01_fase_02' =>
        'Nina plantó la semilla y la regó todos los días.',
      'bosque_magico_nivel_02_fase_01' =>
        'Las ramas comenzaron a brillar durante la noche.',
      'bosque_magico_nivel_02_fase_02' =>
        'Nina y sus amigos prometieron cuidar juntos el bosque.',
      'bosque_magico_nivel_03_fase_01' =>
        'Llegaron cientos de luciérnagas al bosque.',
      'bosque_magico_nivel_03_fase_02' =>
        'Las luciérnagas daban las gracias y se despedían.',
      'isla_de_las_nubes_nivel_01_fase_01' =>
        'Nina descubrió un puente de nubes frente a ella.',
      'isla_de_las_nubes_nivel_01_fase_02' =>
        'Apareció porque Nina cuidó el bosque y su brillo abrió el camino.',
      'isla_de_las_nubes_nivel_01_fase_03' =>
        'Nos muestra que Nina fue valiente y venció su miedo.',
      'isla_de_las_nubes_nivel_02_fase_01' =>
        'Cada flor guardaba una gota de agua gigante.',
      'isla_de_las_nubes_nivel_02_fase_02' =>
        'Porque el viento se quedó dormido y sin su soplido no se abren.',
      'isla_de_las_nubes_nivel_02_fase_03' =>
        'La lluvia del jardín es la que riega el bosque de Nina.',
      'isla_de_las_nubes_nivel_03_fase_01' =>
        'El viento dormía en una cueva escondida entre nubes grises.',
      'isla_de_las_nubes_nivel_03_fase_02' =>
        'Lo despertaron cantando juntos una canción suave.',
      'isla_de_las_nubes_nivel_03_fase_03' =>
        'Comprendió que el cielo y la tierra se cuidan el uno al otro.',
      _ => 'Respondí la pregunta usando lo que comprendí de la lectura.',
    };

    return ApiResult(
      data: TranscriptionResponse(
        text: text,
        language: language,
        backend: 'mock-stt',
        model: 'mock-small',
        durationMs: 420,
      ),
      source: ApiSource.mock,
    );
  }

  @override
  Future<ApiResult<EvaluationResponse>> evaluate(
    EvaluationRequest request,
  ) async {
    await Future<void>.delayed(delay);
    final score = _answerOverlap(request.studentAnswer, request.expectedAnswer);
    final level = score >= 0.5
        ? ComprehensionLevel.correct
        : score >= 0.2
        ? ComprehensionLevel.partial
        : ComprehensionLevel.incorrect;
    final canAdvance = level == ComprehensionLevel.correct;
    final feedback = switch (level) {
      ComprehensionLevel.correct =>
        '¡Muy bien! Encontraste la idea importante de la lectura.',
      ComprehensionLevel.partial =>
        'Vas por buen camino. Recuerda incluir el detalle principal.',
      ComprehensionLevel.incorrect =>
        'Gracias por intentarlo. Volvamos a mirar la parte clave del texto.',
    };

    final evaluation = EvaluationResponse(
      evaluationId: 'mock-evaluation-${DateTime.now().millisecondsSinceEpoch}',
      sessionId: request.sessionId,
      worldId: request.worldId,
      levelId: request.levelId,
      phaseId: request.phaseId,
      comprehensionLevel: level,
      evidence: canAdvance
          ? 'La respuesta incluye la idea central esperada.'
          : 'La respuesta todavía necesita un detalle de la lectura.',
      feedback: feedback,
      nextQuestion: canAdvance
          ? null
          : 'Mira de nuevo el párrafo: ¿qué detalle te ayuda a responder?',
      showAnswer: false,
      progression: EvaluationProgression(
        phaseCompleted: canAdvance,
        canAdvance: canAdvance,
      ),
      reward: EvaluationReward(
        starsAwarded: canAdvance ? 1 : 0,
        pointsAwarded: canAdvance ? 10 : 0,
      ),
      model: 'yachai-mock',
    );
    return ApiResult(data: evaluation, source: ApiSource.mock);
  }

  double _answerOverlap(String studentAnswer, String expectedAnswer) {
    const ignored = {
      'a',
      'al',
      'de',
      'del',
      'el',
      'en',
      'la',
      'las',
      'lo',
      'los',
      'que',
      'se',
      'su',
      'sus',
      'un',
      'una',
      'y',
    };
    final expected = _tokens(
      expectedAnswer,
    ).where((word) => !ignored.contains(word));
    final expectedSet = expected.toSet();
    if (expectedSet.isEmpty) return 0;
    final studentSet = _tokens(studentAnswer).toSet();
    final matches = expectedSet.intersection(studentSet).length;
    return matches / expectedSet.length;
  }

  Iterable<String> _tokens(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-záéíóúüñ0-9 ]'), ' ')
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty);
  }

  @override
  void retryEdge() {}
}

class FallbackLearningApiClient implements LearningApiClient {
  FallbackLearningApiClient(this._edge, this._fallback);

  final LearningApiClient _edge;
  final LearningApiClient _fallback;
  bool _fallbackActive = false;

  @override
  bool get isMockActive => _fallbackActive;

  @override
  bool get supportsEdgeRetry => true;

  @override
  Future<ApiResult<EdgeHealth>> health() {
    return _run(edgeCall: _edge.health, fallbackCall: _fallback.health);
  }

  @override
  Future<ApiResult<TranscriptionResponse>> transcribe({
    required String audioPath,
    required String phaseId,
    String language = 'es',
  }) {
    return _run(
      edgeCall: () => _edge.transcribe(
        audioPath: audioPath,
        phaseId: phaseId,
        language: language,
      ),
      fallbackCall: () => _fallback.transcribe(
        audioPath: audioPath,
        phaseId: phaseId,
        language: language,
      ),
    );
  }

  @override
  Future<ApiResult<EvaluationResponse>> evaluate(EvaluationRequest request) {
    return _run(
      edgeCall: () => _edge.evaluate(request),
      fallbackCall: () => _fallback.evaluate(request),
    );
  }

  Future<ApiResult<T>> _run<T>({
    required Future<ApiResult<T>> Function() edgeCall,
    required Future<ApiResult<T>> Function() fallbackCall,
  }) async {
    if (_fallbackActive) return fallbackCall();

    try {
      return await edgeCall();
    } on EdgeApiException catch (error) {
      if (!error.allowsMockFallback) rethrow;
      _fallbackActive = true;
      final result = await fallbackCall();
      return ApiResult(
        data: result.data,
        source: ApiSource.mock,
        notice:
            'El servidor local no está disponible. Continuamos en modo práctica.',
      );
    }
  }

  @override
  void retryEdge() {
    _fallbackActive = false;
    _edge.retryEdge();
  }
}
