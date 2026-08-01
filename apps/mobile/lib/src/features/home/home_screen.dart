import 'package:flutter/material.dart';

import '../../app/router.dart';
import '../../shared/content_repository.dart';
import '../../shared/progress_controller.dart';
import '../../shared/yachi/yachi_bubble.dart';
import '../../shared/yachi/yachi_poses.dart';
import '../onboarding/profile_scope.dart';
import '../route/route_models.dart';
import 'home_progress_model.dart';
import 'home_widgets.dart';

/// Inicio responde una sola pregunta: **¿qué hago ahora?**
///
/// Es el punto de reanudación de la app. El resumen de recompensas vive en la
/// Biblioteca y la exploración de mundos en la Ruta; aquí no se repiten.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onOpenRoute,
    required this.onOpenLibrary,
    this.progressController,
  });

  /// Cambia al tab Ruta. Se usa cuando no hay nada pendiente que retomar.
  final VoidCallback onOpenRoute;

  /// Cambia al tab Biblioteca.
  final VoidCallback onOpenLibrary;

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
          final progress = HomeProgress.fromController(
            progress: controller,
            content: ContentRepository.instance,
          );

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              YachiBubble(
                pose: _poseFor(progress.stage),
                message: _greeting(name: name, progress: progress),
              ),
              if (progress.streakDays > 0) ...[
                const SizedBox(height: 16),
                StreakChip(days: progress.streakDays),
              ],
              const SizedBox(height: 16),
              if (progress.stage == HomeStage.allComplete)
                AllCompleteCard(onOpenLibrary: onOpenLibrary)
              else
                ContinueCard(
                  progress: progress,
                  onContinue: () => _continue(context, progress),
                ),
              if (progress.lastParagraph != null) ...[
                const SizedBox(height: 16),
                StoryRecapCard(paragraph: progress.lastParagraph!),
              ],
            ],
          );
        },
      ),
    );
  }

  YachiPose _poseFor(HomeStage stage) => switch (stage) {
    HomeStage.fresh => YachiPose.welcome,
    HomeStage.inProgress => YachiPose.explaining,
    HomeStage.allComplete => YachiPose.celebration,
  };

  String _greeting({required String name, required HomeProgress progress}) =>
      switch (progress.stage) {
        HomeStage.fresh =>
          '¡Hola, $name! ¿Empezamos tu primera aventura de lectura?',
        HomeStage.inProgress =>
          '¡Hola, $name! Te quedaste en ${progress.levelTitle}. ¿Seguimos?',
        HomeStage.allComplete =>
          '¡Lo lograste, $name! Completaste ${progress.worldTitle ?? 'todas las aventuras'}.',
      };

  /// Abre el nivel pendiente empujando **mundo y luego nivel**.
  ///
  /// Las dos rutas son necesarias: al terminar una fase,
  /// `LearningSessionRouteScreen` hace `popUntil` buscando [AppRoutes.world];
  /// si esa ruta no estuviera en el stack, vaciaría la pila y dejaría la
  /// pantalla en negro.
  void _continue(BuildContext context, HomeProgress progress) {
    if (!progress.canContinue) {
      onOpenRoute();
      return;
    }
    final navigator = Navigator.of(context);
    navigator.pushNamed(
      AppRoutes.world,
      arguments: WorldMapArgs(worldId: progress.worldId!),
    );
    navigator.pushNamed(
      AppRoutes.level,
      arguments: LevelArgs(
        worldId: progress.worldId!,
        levelId: progress.levelId!,
      ),
    );
  }
}
