import 'package:flutter/material.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../shared/content_repository.dart';
import '../../shared/models/content_models.dart';
import '../../shared/progress_controller.dart';
import '../../shared/widgets/star_row.dart';
import 'route_models.dart';

/// Detalle de un nivel: banner, descripción, lista de fases y botón de inicio.
class LevelScreen extends StatelessWidget {
  const LevelScreen({super.key, required this.worldId, required this.levelId});

  final String worldId;
  final String levelId;

  @override
  Widget build(BuildContext context) {
    final content = ContentRepository.instance;
    final world = content.worldById(worldId);
    final level = content.levelById(worldId, levelId);
    final theme = themeForWorld(Theme.of(context), world.theme);

    return Theme(
      data: theme,
      child: ListenableBuilder(
        listenable: ProgressController.instance,
        builder: (context, _) {
          final progress = ProgressController.instance;
          final completed = progress.isLevelCompleted(level.id);
          final pendingPhase = progress.firstPendingPhase(level);
          final anyPhaseDone = level.phases.any(
            (p) => progress.isPhaseCompleted(p.id),
          );

          return Scaffold(
            appBar: AppBar(title: Text('Nivel ${level.order}')),
            body: SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.asset(
                            contentAsset(level.mapImage),
                            height: 160,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                level.title,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            StarRow(
                              earned: progress.starsForLevel(level),
                              total: level.reward.maxStars,
                              size: 24,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          level.description,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Fases',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final phase in level.phases)
                          Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    progress.isPhaseCompleted(phase.id)
                                    ? theme.colorScheme.primary
                                    : Colors.black12,
                                child: progress.isPhaseCompleted(phase.id)
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                      )
                                    : Text(
                                        '${phase.order}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black54,
                                        ),
                                      ),
                              ),
                              title: Text(
                                'Fase ${phase.order}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                phase.question,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: pendingPhase == null
                            ? null
                            : () => Navigator.pushNamed(
                                context,
                                AppRoutes.phase,
                                arguments: PhaseArgs(
                                  worldId: worldId,
                                  levelId: levelId,
                                  phaseId: pendingPhase.id,
                                ),
                              ),
                        child: Text(
                          completed
                              ? '¡Nivel completado!'
                              : anyPhaseDone
                              ? 'Continuar'
                              : '¡Empezar!',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
