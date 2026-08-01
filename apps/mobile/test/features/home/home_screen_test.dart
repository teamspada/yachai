import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/app/router.dart';
import 'package:mobile/src/features/home/home_screen.dart';
import 'package:mobile/src/features/home/home_widgets.dart';
import 'package:mobile/src/features/onboarding/profile_controller.dart';
import 'package:mobile/src/features/onboarding/profile_model.dart';
import 'package:mobile/src/features/onboarding/profile_scope.dart';
import 'package:mobile/src/shared/content_repository.dart';
import 'package:mobile/src/shared/models/progress_state.dart';
import 'package:mobile/src/shared/progress_controller.dart';

import '../../support/fake_profile_repository.dart';

/// Registra los nombres de las rutas empujadas, en orden.
class _PushRecorder extends NavigatorObserver {
  _PushRecorder(this.pushed);

  final List<String?> pushed;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route.settings.name);
    super.didPush(route, previousRoute);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() => ContentRepository.instance.load());

  /// Monta Inicio con el progreso dado y devuelve los contadores de taps.
  Future<({List<String> taps})> pumpHome(
    WidgetTester tester,
    ProgressState state,
  ) async {
    final profileController = ProfileController(
      repository: FakeProfileRepository(
        initial: Profile(
          profileId: 'profile_1',
          name: 'Luna',
          avatarId: 'yachi_blue',
          createdAt: DateTime.utc(2026, 8, 1),
        ),
      ),
    );
    await profileController.load();

    final progress = ProgressController(
      repository: InMemoryProgressRepository(initialState: state),
    );
    await progress.load();

    final taps = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScope(
          controller: profileController,
          child: HomeScreen(
            progressController: progress,
            onOpenRoute: () => taps.add('route'),
            onOpenLibrary: () => taps.add('library'),
          ),
        ),
      ),
    );
    return (taps: taps);
  }

  testWidgets('sin progreso invita a empezar la primera aventura', (
    tester,
  ) async {
    await pumpHome(tester, ProgressState(profileId: 'profile_demo_01'));

    expect(find.textContaining('¡Hola, Luna!'), findsOneWidget);
    expect(find.textContaining('primera aventura'), findsOneWidget);
    expect(find.text('¡Empezar!'), findsOneWidget);
    // Nada que recordar todavía.
    expect(find.byType(StoryRecapCard), findsNothing);
    // Sin racha aún.
    expect(find.byType(StreakChip), findsNothing);
  });

  testWidgets('a medio nivel muestra dónde retomar, racha y recap', (
    tester,
  ) async {
    await pumpHome(
      tester,
      ProgressState(
        profileId: 'profile_demo_01',
        activeWorldId: 'bosque_magico',
        lastLevelId: 'bosque_magico_nivel_01',
        lastPhaseId: 'bosque_magico_nivel_01_fase_01',
        completedPhases: const ['bosque_magico_nivel_01_fase_01'],
        streakDays: 3,
      ),
    );

    expect(find.textContaining('Te quedaste en'), findsOneWidget);
    expect(find.text('El bosque mágico'), findsOneWidget);
    expect(find.text('Nivel 1 · La semilla viajera'), findsOneWidget);
    expect(find.text('1 de 2 fases'), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);
    expect(find.text('3 días seguidos'), findsOneWidget);

    // El recap trae el párrafo real de la fase completada.
    expect(find.byType(StoryRecapCard), findsOneWidget);
    expect(find.textContaining('semilla dorada'), findsOneWidget);

    // Estrellas y puntos son de la Biblioteca: aquí no se repiten.
    expect(find.textContaining('Estrellas'), findsNothing);
    expect(find.textContaining('Puntos'), findsNothing);
  });

  testWidgets('Continuar empuja mundo y nivel, no solo el nivel', (
    tester,
  ) async {
    final profileController = ProfileController(
      repository: FakeProfileRepository(
        initial: Profile(
          profileId: 'profile_1',
          name: 'Luna',
          avatarId: 'yachi_blue',
          createdAt: DateTime.utc(2026, 8, 1),
        ),
      ),
    );
    await profileController.load();

    final progress = ProgressController(
      repository: InMemoryProgressRepository(
        initialState: ProgressState(
          profileId: 'profile_demo_01',
          activeWorldId: 'bosque_magico',
          lastLevelId: 'bosque_magico_nivel_01',
          completedPhases: const ['bosque_magico_nivel_01_fase_01'],
        ),
      ),
    );
    await progress.load();

    final pushed = <String?>[];
    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: onGenerateRoute,
        navigatorObservers: [_PushRecorder(pushed)],
        home: ProfileScope(
          controller: profileController,
          child: HomeScreen(
            progressController: progress,
            onOpenRoute: () {},
            onOpenLibrary: () {},
          ),
        ),
      ),
    );

    await tester.tap(find.text('Continuar'));
    await tester.pumpAndSettle();

    // El mapa del mundo debe quedar debajo del nivel: al terminar una fase,
    // LearningSessionRouteScreen hace popUntil buscando AppRoutes.world y sin
    // esa ruta en el stack la app se quedaría en negro.
    expect(pushed, containsAllInOrder([AppRoutes.world, AppRoutes.level]));
  });

  testWidgets('con todo completo celebra y ofrece ver los logros', (
    tester,
  ) async {
    final result = await pumpHome(
      tester,
      ProgressState(
        profileId: 'profile_demo_01',
        activeWorldId: 'bosque_magico',
        completedPhases: const [
          'bosque_magico_nivel_01_fase_01',
          'bosque_magico_nivel_01_fase_02',
          'bosque_magico_nivel_02_fase_01',
          'bosque_magico_nivel_02_fase_02',
        ],
        completedLevels: const [
          'bosque_magico_nivel_01',
          'bosque_magico_nivel_02',
        ],
        completedWorlds: const ['bosque_magico'],
      ),
    );

    expect(find.textContaining('¡Lo lograste, Luna!'), findsOneWidget);
    expect(find.byType(AllCompleteCard), findsOneWidget);
    expect(find.byType(ContinueCard), findsNothing);

    await tester.tap(find.text('Ver mis logros'));
    await tester.pump();
    expect(result.taps, ['library']);
  });
}
