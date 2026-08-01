import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/app/router.dart';
import 'package:mobile/src/app/theme.dart';
import 'package:mobile/src/features/route/phase_mock_screen.dart';
import 'package:mobile/src/features/route/world_selector_screen.dart';
import 'package:mobile/src/shared/content_repository.dart';
import 'package:mobile/src/shared/progress_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('flujo selector → mapa → nivel → fase', (tester) async {
    await ContentRepository.instance.load();
    await ProgressController.instance.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: buildYachaiTheme(),
        home: const WorldSelectorScreen(),
        onGenerateRoute: onGenerateRoute,
      ),
    );
    await tester.pumpAndSettle();

    // Selector: mundo disponible y previews bloqueadas.
    expect(find.text('Tu Ruta'), findsOneWidget);
    expect(find.text('El bosque mágico'), findsOneWidget);
    expect(find.text('La isla de las nubes'), findsOneWidget);

    // Al mapa del mundo. El nodo desbloqueado pulsa para siempre, así que
    // desde aquí se usan pumps con duración fija en vez de pumpAndSettle.
    await tester.tap(find.text('El bosque mágico'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('La semilla viajera'), findsOneWidget);
    expect(find.text('El árbol de las luces'), findsOneWidget);

    // Nodo 1 desbloqueado → pantalla de nivel.
    await tester.tap(find.text('La semilla viajera'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('¡Empezar!'), findsOneWidget);

    // A la primera fase.
    await tester.tap(find.text('¡Empezar!'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PhaseMockScreen), findsOneWidget);
    expect(find.text('¿Qué encontró Nina entre las hojas?'), findsOneWidget);

    // Responder: grabación simulada (1.5 s) → feedback → continuar.
    await tester.tap(find.text('Responder'));
    await tester.pump(const Duration(milliseconds: 1600));
    expect(find.text('Continuar'), findsOneWidget);

    await tester.tap(find.text('Continuar'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    // Avanza a la fase 2 del mismo nivel.
    expect(
      find.text('¿Qué hizo Nina para ayudar a crecer la semilla?'),
      findsOneWidget,
    );
    expect(
      ProgressController.instance
          .isPhaseCompleted('bosque_magico_nivel_01_fase_01'),
      isTrue,
    );
  });
}
