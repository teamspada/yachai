import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/shared/models/progress_state.dart';
import 'package:mobile/src/shared/progress_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('local repository persists the complete progress state', () async {
    final repository = LocalProgressRepository();
    final updatedAt = DateTime.utc(2026, 8, 1, 16, 30);
    final state = ProgressState(
      profileId: 'profile_1',
      activeWorldId: 'bosque_magico',
      lastLevelId: 'nivel_1',
      lastPhaseId: 'fase_2',
      completedPhases: ['fase_1', 'fase_2'],
      completedLevels: ['nivel_1'],
      completedWorlds: ['bosque_magico'],
      totalPoints: 160,
      totalStars: 6,
      medals: ['medalla_bosque_magico'],
      streakDays: 2,
      updatedAt: updatedAt,
    );

    await repository.save(state);
    final restored = await LocalProgressRepository().load();

    expect(restored.profileId, 'profile_1');
    expect(restored.completedPhases, ['fase_1', 'fase_2']);
    expect(restored.completedLevels, ['nivel_1']);
    expect(restored.completedWorlds, ['bosque_magico']);
    expect(restored.totalPoints, 160);
    expect(restored.totalStars, 6);
    expect(restored.medals, ['medalla_bosque_magico']);
    expect(restored.streakDays, 2);
    expect(restored.updatedAt, updatedAt);
  });

  test('local repository starts with empty progress', () async {
    final state = await LocalProgressRepository().load();

    expect(state.completedPhases, isEmpty);
    expect(state.totalPoints, 0);
    expect(state.totalStars, 0);
  });
}
