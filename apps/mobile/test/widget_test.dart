import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/app/router.dart';
import 'package:mobile/src/app/theme.dart';
import 'package:mobile/src/core/audio/recorder.dart';
import 'package:mobile/src/core/networking/mock_learning_api_client.dart';
import 'package:mobile/src/features/learning_session/learning_session_route_screen.dart';
import 'package:mobile/src/features/route/world_selector_screen.dart';
import 'package:mobile/src/shared/content_repository.dart';
import 'package:mobile/src/shared/progress_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('flujo selector → mapa → nivel → fase', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await ContentRepository.instance.load();
    await ProgressController.instance.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: buildYachaiTheme(),
        home: const WorldSelectorScreen(),
        onGenerateRoute: (settings) => onGenerateRoute(
          settings,
          learningApiClient: const MockLearningApiClient(delay: Duration.zero),
          recorderFactory: _FakeRecorder.new,
        ),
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
    expect(find.byType(LearningSessionRouteScreen), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('¿Qué encontró Nina entre las hojas?'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('¿Qué encontró Nina entre las hojas?'), findsOneWidget);
    expect(find.text('Escribe o graba tu respuesta'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Una respuesta escrita.');
    expect(find.text('Una respuesta escrita.'), findsOneWidget);

    // Responder con recorder/API inyectados → feedback → continuar.
    await tester.scrollUntilVisible(
      find.text('Grabar mi respuesta'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Grabar mi respuesta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Grabar mi respuesta'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Terminar y transcribir'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Terminar y transcribir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Terminar y transcribir'));
    await tester.pumpAndSettle();
    expect(find.textContaining('semilla dorada'), findsWidgets);
    _expectVisible(tester, find.text('Escribe o graba tu respuesta'));

    await tester.scrollUntilVisible(
      find.text('Enviar respuesta'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Enviar respuesta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enviar respuesta'));
    await tester.pumpAndSettle();
    _expectVisible(tester, find.textContaining('¡Muy bien!'));
    await tester.scrollUntilVisible(
      find.text('Completar aventura'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(find.text('Completar aventura'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completar aventura'));
    await tester.pumpAndSettle();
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
      ProgressController.instance.isPhaseCompleted(
        'bosque_magico_nivel_01_fase_01',
      ),
      isTrue,
    );
  });
}

void _expectVisible(WidgetTester tester, Finder finder) {
  final rect = tester.getRect(finder);
  expect(rect.top, greaterThanOrEqualTo(0));
  expect(rect.bottom, lessThanOrEqualTo(tester.view.physicalSize.height));
}

class _FakeRecorder implements AnswerRecorder {
  @override
  Future<void> cancel() async {}

  @override
  Future<void> dispose() async {}

  @override
  Future<void> start() async {}

  @override
  Future<String?> stop() async => 'fake-answer.m4a';
}
