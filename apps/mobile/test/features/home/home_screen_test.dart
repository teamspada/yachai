import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/features/home/home_screen.dart';
import 'package:mobile/src/features/onboarding/profile_controller.dart';
import 'package:mobile/src/features/onboarding/profile_model.dart';
import 'package:mobile/src/features/onboarding/profile_scope.dart';

import '../../support/fake_profile_repository.dart';

void main() {
  testWidgets('shows a personalized greeting, mock progress, and a Continuar button', (tester) async {
    final profile = Profile(
      profileId: 'profile_1',
      name: 'Luna',
      avatarId: 'yachi_blue',
      createdAt: DateTime.utc(2026, 8, 1),
    );
    final controller = ProfileController(repository: FakeProfileRepository(initial: profile));
    await controller.load();

    var continued = false;
    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScope(
          controller: controller,
          child: HomeScreen(onContinue: () => continued = true),
        ),
      ),
    );

    expect(find.text('¡Hola, Luna!'), findsOneWidget);
    expect(find.text('El bosque mágico'), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);

    await tester.tap(find.text('Continuar'));
    await tester.pump();
    expect(continued, isTrue);
  });
}
