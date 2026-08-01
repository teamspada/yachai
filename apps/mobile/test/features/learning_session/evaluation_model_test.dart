import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/features/learning_session/evaluation_model.dart';

void main() {
  group('EvaluationResponse', () {
    test('valida y convierte la respuesta definida por el contrato', () {
      final response = EvaluationResponse.fromJson(_validEvaluationJson());

      expect(response.comprehensionLevel, ComprehensionLevel.correct);
      expect(response.progression.canAdvance, isTrue);
      expect(response.reward.starsAwarded, 1);
      expect(response.nextQuestion, isNull);
    });

    test('rechaza niveles de comprensión fuera del contrato', () {
      final json = _validEvaluationJson()
        ..['comprehension_level'] = 'almost_correct';

      expect(
        () => EvaluationResponse.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });
  });
}

Map<String, dynamic> _validEvaluationJson() => {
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
