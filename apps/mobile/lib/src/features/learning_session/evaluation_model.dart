class EvaluationRequest {
  const EvaluationRequest({
    required this.sessionId,
    required this.worldId,
    required this.levelId,
    required this.phaseId,
    required this.grade,
    required this.reading,
    required this.question,
    required this.expectedAnswer,
    required this.evaluationCriteria,
    required this.studentAnswer,
    required this.attempt,
  });

  final String sessionId;
  final String worldId;
  final String levelId;
  final String phaseId;
  final int grade;
  final String reading;
  final String question;
  final String expectedAnswer;
  final List<String> evaluationCriteria;
  final String studentAnswer;
  final int attempt;

  Map<String, Object> toJson() => {
    'session_id': sessionId,
    'world_id': worldId,
    'level_id': levelId,
    'phase_id': phaseId,
    'grade': grade,
    'reading': reading,
    'question': question,
    'expected_answer': expectedAnswer,
    'evaluation_criteria': evaluationCriteria,
    'student_answer': studentAnswer,
    'attempt': attempt,
  };
}

enum ComprehensionLevel {
  correct,
  partial,
  incorrect;

  static ComprehensionLevel parse(Object? value) {
    return switch (value) {
      'correct' => correct,
      'partial' => partial,
      'incorrect' => incorrect,
      _ => throw const FormatException('comprehension_level inválido'),
    };
  }
}

class EvaluationProgression {
  const EvaluationProgression({
    required this.phaseCompleted,
    required this.canAdvance,
  });

  final bool phaseCompleted;
  final bool canAdvance;

  factory EvaluationProgression.fromJson(Map<String, dynamic> json) {
    return EvaluationProgression(
      phaseCompleted: _requiredBool(json, 'phase_completed'),
      canAdvance: _requiredBool(json, 'can_advance'),
    );
  }
}

class EvaluationReward {
  const EvaluationReward({
    required this.starsAwarded,
    required this.pointsAwarded,
  });

  final int starsAwarded;
  final int pointsAwarded;

  factory EvaluationReward.fromJson(Map<String, dynamic> json) {
    return EvaluationReward(
      starsAwarded: _requiredInt(json, 'stars_awarded'),
      pointsAwarded: _requiredInt(json, 'points_awarded'),
    );
  }
}

class EvaluationResponse {
  const EvaluationResponse({
    required this.evaluationId,
    required this.sessionId,
    required this.worldId,
    required this.levelId,
    required this.phaseId,
    required this.comprehensionLevel,
    required this.evidence,
    required this.feedback,
    required this.nextQuestion,
    required this.showAnswer,
    required this.progression,
    required this.reward,
    required this.model,
  });

  final String evaluationId;
  final String sessionId;
  final String worldId;
  final String levelId;
  final String phaseId;
  final ComprehensionLevel comprehensionLevel;
  final String evidence;
  final String feedback;
  final String? nextQuestion;
  final bool showAnswer;
  final EvaluationProgression progression;
  final EvaluationReward reward;
  final String model;

  factory EvaluationResponse.fromJson(Map<String, dynamic> json) {
    final progression = _requiredMap(json, 'progression');
    final reward = _requiredMap(json, 'reward');
    final nextQuestionValue = json['next_question'];
    if (nextQuestionValue != null && nextQuestionValue is! String) {
      throw const FormatException('next_question debe ser texto o null');
    }

    return EvaluationResponse(
      evaluationId: _requiredString(json, 'evaluation_id'),
      sessionId: _requiredString(json, 'session_id'),
      worldId: _requiredString(json, 'world_id'),
      levelId: _requiredString(json, 'level_id'),
      phaseId: _requiredString(json, 'phase_id'),
      comprehensionLevel: ComprehensionLevel.parse(json['comprehension_level']),
      evidence: _requiredString(json, 'evidence'),
      feedback: _requiredString(json, 'feedback'),
      nextQuestion: nextQuestionValue as String?,
      showAnswer: _requiredBool(json, 'show_answer'),
      progression: EvaluationProgression.fromJson(progression),
      reward: EvaluationReward.fromJson(reward),
      model: _requiredString(json, 'model'),
    );
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('$key debe ser un texto no vacío');
  }
  return value;
}

bool _requiredBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! bool) {
    throw FormatException('$key debe ser booleano');
  }
  return value;
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! int) {
    throw FormatException('$key debe ser entero');
  }
  return value;
}

Map<String, dynamic> _requiredMap(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is! Map<String, dynamic>) {
    throw FormatException('$key debe ser un objeto');
  }
  return value;
}
