import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/app/theme.dart';
import 'package:mobile/src/features/settings/edge_server_settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows the compiled server and rejects an invalid URL', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildYachaiTheme(),
        home: const EdgeServerSettingsScreen(),
      ),
    );

    expect(find.text('Servidor local'), findsOneWidget);
    expect(find.text('http://10.0.2.2:8000'), findsNWidgets(2));

    await tester.enterText(find.byType(TextField), 'servidor-invalido');
    await tester.tap(find.text('Probar y guardar'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Escribe una URL válida'), findsOneWidget);
  });
}
