import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/app/router.dart';
import 'package:mobile/src/core/widgets/profile_avatar.dart';
import 'package:mobile/src/features/onboarding/profile_controller.dart';
import 'package:mobile/src/features/onboarding/profile_scope.dart';
import 'package:mobile/src/features/onboarding/profile_setup_screen.dart';

import '../../support/fake_profile_repository.dart';

Future<void> _pump(WidgetTester tester, ProfileController controller) async {
  await tester.pumpWidget(
    MaterialApp(
      routes: {AppRoutes.shell: (_) => const Scaffold(body: Text('SHELL'))},
      home: ProfileScope(
        controller: controller,
        child: const ProfileSetupScreen(),
      ),
    ),
  );
}

bool _submitEnabled(WidgetTester tester) =>
    tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed != null;

void main() {
  testWidgets('submit is disabled until a name and an avatar are chosen', (tester) async {
    final controller = ProfileController(repository: FakeProfileRepository());
    await _pump(tester, controller);

    expect(_submitEnabled(tester), isFalse);

    await tester.enterText(find.byType(TextField), 'Luna');
    await tester.pump();
    expect(_submitEnabled(tester), isFalse, reason: 'no avatar selected yet');

    await tester.tap(find.byType(ProfileAvatar).first);
    await tester.pump();
    expect(_submitEnabled(tester), isTrue);
  });

  testWidgets('submitting saves the profile and navigates to the shell', (tester) async {
    final repository = FakeProfileRepository();
    final controller = ProfileController(repository: repository);
    await _pump(tester, controller);

    await tester.enterText(find.byType(TextField), 'Luna');
    await tester.tap(find.byType(ProfileAvatar).first);
    await tester.pump();

    await tester.ensureVisible(find.text('Crear perfil'));
    await tester.tap(find.text('Crear perfil'));
    await tester.pumpAndSettle();

    expect(repository.saveCallCount, 1);
    expect(controller.profile?.name, 'Luna');
    expect(find.text('SHELL'), findsOneWidget);
  });
}
