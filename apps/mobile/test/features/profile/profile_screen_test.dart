import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/app/theme.dart';
import 'package:mobile/src/core/widgets/profile_avatar.dart';
import 'package:mobile/src/features/onboarding/profile_controller.dart';
import 'package:mobile/src/features/onboarding/profile_model.dart';
import 'package:mobile/src/features/onboarding/profile_scope.dart';
import 'package:mobile/src/features/profile/profile_screen.dart';

import '../../support/fake_profile_repository.dart';

Profile _luna() => Profile(
      profileId: 'profile_1',
      name: 'Luna',
      avatarId: 'yachi_blue',
      createdAt: DateTime(2026, 8, 1),
    );

Future<ProfileController> _pump(WidgetTester tester, {Profile? profile}) async {
  final controller = ProfileController(
    repository: FakeProfileRepository(initial: profile ?? _luna()),
  );
  await controller.load();

  await tester.pumpWidget(
    MaterialApp(
      theme: buildYachaiTheme(),
      home: ProfileScope(controller: controller, child: const ProfileScreen()),
    ),
  );
  await tester.pumpAndSettle();
  return controller;
}

void main() {
  testWidgets('shows the name, avatar label, member-since date and privacy note',
      (tester) async {
    await _pump(tester);

    expect(find.text('Mi perfil'), findsOneWidget);
    expect(find.text('Luna'), findsOneWidget);
    expect(find.text('Cuy turquesa'), findsOneWidget);
    expect(find.text('1 de agosto de 2026'), findsOneWidget);

    // La nota de privacidad va al final de la lista, fuera del viewport.
    await tester.scrollUntilVisible(find.text('Tu perfil es privado'), 200);
    expect(find.text('Tu perfil es privado'), findsOneWidget);
  });

  testWidgets('deliberately shows no progress stats (those live in Biblioteca)',
      (tester) async {
    await _pump(tester);

    expect(find.textContaining('Estrellas'), findsNothing);
    expect(find.textContaining('Puntos'), findsNothing);
    expect(find.textContaining('Racha'), findsNothing);
  });

  testWidgets('editing the name persists it and returns to view mode',
      (tester) async {
    final controller = await _pump(tester);

    await tester.tap(find.text('Editar perfil'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Lunita');
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(controller.profile?.name, 'Lunita');
    expect(find.text('Lunita'), findsWidgets);
    expect(find.text('Editar perfil'), findsOneWidget, reason: 'back to view mode');
  });

  testWidgets('editing the avatar persists the new avatar id', (tester) async {
    final controller = await _pump(tester);

    await tester.tap(find.text('Editar perfil'));
    await tester.pumpAndSettle();

    // El cuarto avatar del catálogo es `yachi_purple`.
    await tester.tap(find.byType(ProfileAvatar).at(3));
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(controller.profile?.avatarId, 'yachi_purple');
    expect(find.text('Mariposa lila'), findsOneWidget);
  });

  testWidgets('cancelling discards the edits', (tester) async {
    final controller = await _pump(tester);

    await tester.tap(find.text('Editar perfil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Otro nombre');
    await tester.pump();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(controller.profile?.name, 'Luna');
    expect(find.text('Otro nombre'), findsNothing);
  });

  testWidgets('an empty name blocks saving', (tester) async {
    await _pump(tester);

    await tester.tap(find.text('Editar perfil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();

    final save = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Guardar'),
    );
    expect(save.onPressed, isNull);
  });
}
