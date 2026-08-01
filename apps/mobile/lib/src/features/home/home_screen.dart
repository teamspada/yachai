import 'package:flutter/material.dart';

import '../../core/widgets/pill_button.dart';
import '../onboarding/profile_scope.dart';
import 'home_widgets.dart';
import 'progress_mock_data.dart';

/// Inicio: Yachi's greeting, current progress, and the button to continue
/// the pending activity. Progress is mocked until Ruta/learning_session and
/// real storage exist; [onContinue] just switches to the Ruta tab for now.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final profile = ProfileScope.of(context).profile;
    final name = profile?.name ?? 'amigo';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          YachiGreetingCard(name: name),
          const SizedBox(height: 16),
          ProgressSummaryCard(progress: mockHomeProgress),
          const SizedBox(height: 24),
          PillButton(label: 'Continuar', onPressed: onContinue),
        ],
      ),
    );
  }
}
