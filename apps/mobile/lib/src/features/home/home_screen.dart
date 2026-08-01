import 'package:flutter/material.dart';

import '../../core/widgets/pill_button.dart';
import '../../shared/content_repository.dart';
import '../../shared/progress_controller.dart';
import '../onboarding/profile_scope.dart';
import 'home_progress_model.dart';
import 'home_widgets.dart';

/// Inicio: saludo, progreso local y acceso a la siguiente actividad.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onContinue,
    this.progressController,
  });

  final VoidCallback onContinue;
  final ProgressController? progressController;

  @override
  Widget build(BuildContext context) {
    final profile = ProfileScope.of(context).profile;
    final name = profile?.name ?? 'amigo';
    final controller = progressController ?? ProgressController.instance;

    return SafeArea(
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final progress = HomeProgress.fromState(
            state: controller.state,
            worlds: ContentRepository.instance.worlds,
          );
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              YachiGreetingCard(name: name),
              const SizedBox(height: 16),
              ProgressSummaryCard(progress: progress),
              const SizedBox(height: 24),
              PillButton(label: 'Continuar', onPressed: onContinue),
            ],
          );
        },
      ),
    );
  }
}
