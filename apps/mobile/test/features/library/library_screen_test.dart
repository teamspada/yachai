import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/app/theme.dart';
import 'package:mobile/src/features/library/library_screen.dart';
import 'package:mobile/src/shared/content_repository.dart';
import 'package:mobile/src/shared/models/progress_state.dart';
import 'package:mobile/src/shared/progress_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => ContentRepository.instance.load());

  testWidgets('shows rewards, world completion, medal, and achievements', (
    tester,
  ) async {
    final controller = ProgressController(
      repository: InMemoryProgressRepository(
        initialState: ProgressState(
          profileId: 'profile_1',
          completedPhases: const [
            'bosque_magico_nivel_01_fase_01',
            'bosque_magico_nivel_01_fase_02',
            'bosque_magico_nivel_02_fase_01',
            'bosque_magico_nivel_02_fase_02',
            'bosque_magico_nivel_03_fase_01',
            'bosque_magico_nivel_03_fase_02',
          ],
          completedLevels: const [
            'bosque_magico_nivel_01',
            'bosque_magico_nivel_02',
            'bosque_magico_nivel_03',
          ],
          completedWorlds: const ['bosque_magico'],
          totalPoints: 190,
          totalStars: 9,
          medals: const ['medalla_bosque_magico'],
        ),
      ),
    );
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: buildYachaiTheme(),
        home: Scaffold(body: LibraryScreen(progressController: controller)),
      ),
    );

    expect(find.text('Mi Biblioteca'), findsOneWidget);
    expect(find.text('190'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);
    expect(find.text('3 de 3 niveles'), findsOneWidget);
    expect(find.text('Completado'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Guardián del bosque'),
      250,
      scrollable: find.byType(Scrollable),
    );
    expect(find.text('Guardián del bosque'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Guardián de historias'),
      250,
      scrollable: find.byType(Scrollable),
    );
    expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(4));
  });
}
