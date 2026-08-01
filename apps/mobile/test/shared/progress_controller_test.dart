import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/shared/content_repository.dart';
import 'package:mobile/src/shared/progress_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => ContentRepository.instance.load());

  test('awards stars, points, and a medal exactly once', () async {
    final controller = ProgressController();
    await controller.load();

    await controller.completePhase(
      worldId: 'bosque_magico',
      levelId: 'bosque_magico_nivel_01',
      phaseId: 'bosque_magico_nivel_01_fase_01',
    );
    await controller.completePhase(
      worldId: 'bosque_magico',
      levelId: 'bosque_magico_nivel_01',
      phaseId: 'bosque_magico_nivel_01_fase_01',
    );

    expect(controller.state.completedPhases, hasLength(1));
    expect(controller.state.totalStars, 0);
    expect(controller.state.totalPoints, 0);

    final firstLevel = await controller.completePhase(
      worldId: 'bosque_magico',
      levelId: 'bosque_magico_nivel_01',
      phaseId: 'bosque_magico_nivel_01_fase_02',
    );

    expect(firstLevel.levelCompleted, isTrue);
    expect(firstLevel.starsEarned, 3);
    expect(firstLevel.pointsEarned, 30);

    await controller.completePhase(
      worldId: 'bosque_magico',
      levelId: 'bosque_magico_nivel_02',
      phaseId: 'bosque_magico_nivel_02_fase_01',
    );
    final secondLevel = await controller.completePhase(
      worldId: 'bosque_magico',
      levelId: 'bosque_magico_nivel_02',
      phaseId: 'bosque_magico_nivel_02_fase_02',
    );

    expect(secondLevel.levelCompleted, isTrue);
    expect(secondLevel.worldCompleted, isFalse);

    await controller.completePhase(
      worldId: 'bosque_magico',
      levelId: 'bosque_magico_nivel_03',
      phaseId: 'bosque_magico_nivel_03_fase_01',
    );
    final world = await controller.completePhase(
      worldId: 'bosque_magico',
      levelId: 'bosque_magico_nivel_03',
      phaseId: 'bosque_magico_nivel_03_fase_02',
    );

    expect(world.levelCompleted, isTrue);
    expect(world.worldCompleted, isTrue);
    expect(world.medal?.medalTitle, 'Guardián del bosque');
    expect(controller.state.totalStars, 9);
    expect(controller.state.totalPoints, 190);
    expect(controller.state.medals, ['medalla_bosque_magico']);

    final repeated = await controller.completePhase(
      worldId: 'bosque_magico',
      levelId: 'bosque_magico_nivel_03',
      phaseId: 'bosque_magico_nivel_03_fase_02',
    );
    expect(repeated.levelCompleted, isFalse);
    expect(repeated.worldCompleted, isFalse);
    expect(controller.state.totalPoints, 190);
  });
}
