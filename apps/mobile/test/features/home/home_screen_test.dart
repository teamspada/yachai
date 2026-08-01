import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/features/home/home_screen.dart';
import 'package:mobile/src/features/onboarding/profile_controller.dart';
import 'package:mobile/src/features/onboarding/profile_model.dart';
import 'package:mobile/src/features/onboarding/profile_scope.dart';
import 'package:mobile/src/shared/content_repository.dart';
import 'package:mobile/src/shared/models/progress_state.dart';
import 'package:mobile/src/shared/progress_controller.dart';

import '../../support/fake_profile_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => ContentRepository.instance.load());

  testWidgets('shows a personalized greeting, local progress, and Continuar', (
    tester,
  ) async {
    final profile = Profile(
      profileId: 'profile_1',
      name: 'Luna',
      avatarId: 'yachi_blue',
      createdAt: DateTime.utc(2026, 8, 1),
    );
    final controller = ProfileController(
      repository: FakeProfileRepository(initial: profile),
    );
    await controller.load();
    final progress = ProgressController(
      repository: InMemoryProgressRepository(
        initialState: ProgressState(
          profileId: 'profile_1',
          activeWorldId: 'bosque_magico',
          lastLevelId: 'bosque_magico_nivel_01',
          completedPhases: const ['bosque_magico_nivel_01_fase_01'],
          totalStars: 3,
          totalPoints: 30,
        ),
      ),
    );
    await progress.load();

    var continued = false;
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScope(
          controller: controller,
          child: HomeScreen(
            progressController: progress,
            onContinue: () => continued = true,
          ),
        ),
      ),
    );

    expect(find.text('¡Hola, Luna!'), findsOneWidget);
    expect(find.text('El bosque mágico'), findsOneWidget);
    expect(find.text('1 de 2 fases completadas'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);

    await tester.tap(find.text('Continuar'));
    await tester.pump();
    expect(continued, isTrue);
  });
}
