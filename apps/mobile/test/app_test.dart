import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/app/app.dart';
import 'package:mobile/src/core/widgets/profile_avatar.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('welcome -> create profile -> shell with working tabs', (
    tester,
  ) async {
    await tester.pumpWidget(const YachAiApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('Soy Yachi'), findsOneWidget);
    expect(find.text('Comenzar'), findsOneWidget);

    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();

    expect(find.text('¿Cómo te llamas?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Luna');
    await tester.tap(find.byType(ProfileAvatar).first);
    await tester.pump();
    await tester.ensureVisible(find.text('Crear perfil'));
    await tester.tap(find.text('Crear perfil'));
    await tester.pumpAndSettle();

    expect(find.textContaining('¡Hola, Luna!'), findsOneWidget);
    expect(find.byIcon(Icons.home_rounded), findsOneWidget);
    expect(find.byIcon(Icons.map_rounded), findsOneWidget);
    expect(find.byIcon(Icons.menu_book_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.map_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Ruta'), findsWidgets);

    await tester.tap(find.byIcon(Icons.home_rounded));
    await tester.pumpAndSettle();
    // Sin contenido cargado en este test no hay nivel pendiente, así que el
    // CTA cae al tab Ruta en vez de abrir un nivel.
    await tester.tap(find.text('¡Empezar!'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.map_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_book_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Mi Biblioteca'), findsOneWidget);
  });

  testWidgets('a saved profile skips the welcome screen on next launch', (
    tester,
  ) async {
    await tester.pumpWidget(const YachAiApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Comenzar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Luna');
    await tester.tap(find.byType(ProfileAvatar).first);
    await tester.pump();
    await tester.ensureVisible(find.text('Crear perfil'));
    await tester.tap(find.text('Crear perfil'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const YachAiApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('¡Hola, Luna!'), findsOneWidget);
    expect(find.text('Comenzar'), findsNothing);
  });
}
