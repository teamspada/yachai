import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/widgets/pill_button.dart';
import 'home_progress_model.dart';

/// Chip de racha. Es la única métrica que muestra Inicio: estrellas, puntos y
/// medallas viven en la Biblioteca y no se repiten aquí.
class StreakChip extends StatelessWidget {
  const StreakChip({super.key, required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final label = days == 1 ? '1 día seguido' : '$days días seguidos';
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: YachaiColors.tertiary.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🔥', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

/// El corazón de Inicio: retomar la actividad pendiente en un solo tap.
class ContinueCard extends StatelessWidget {
  const ContinueCard({
    super.key,
    required this.progress,
    required this.onContinue,
  });

  final HomeProgress progress;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = progress.worldTheme?.primaryColor ?? YachaiColors.primary;
    final total = progress.phasesTotal;
    final done = progress.phasesCompleted;
    final isFirstTime = progress.stage == HomeStage.fresh;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (progress.levelImage != null)
            Image.asset(
              progress.levelImage!,
              height: 140,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _ImageFallback(color: accent),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  progress.worldTitle ?? 'Tu aventura',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  progress.levelTitle ?? 'Empieza cuando quieras',
                  style: theme.textTheme.titleLarge,
                ),
                if (total > 0) ...[
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: done / total,
                      minHeight: 10,
                      backgroundColor: accent.withValues(alpha: 0.15),
                      valueColor: AlwaysStoppedAnimation<Color>(accent),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('$done de $total fases', style: theme.textTheme.bodyMedium),
                ],
                const SizedBox(height: 20),
                PillButton(
                  label: isFirstTime ? '¡Empezar!' : 'Continuar',
                  icon: Icons.play_arrow_rounded,
                  onPressed: onContinue,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Retoma el hilo del cuento mostrando el párrafo de la última fase completada.
/// Para una app de comprensión lectora, recordar dónde quedó la historia antes
/// de seguir es parte del aprendizaje.
class StoryRecapCard extends StatelessWidget {
  const StoryRecapCard({super.key, required this.paragraph});

  final String paragraph;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.auto_stories_rounded,
                  size: 20,
                  color: YachaiColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Recuerda dónde te quedaste',
                    style: theme.textTheme.titleLarge?.copyWith(fontSize: 17),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              paragraph,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Estado final: ya no queda contenido pendiente por hacer.
class AllCompleteCard extends StatelessWidget {
  const AllCompleteCard({super.key, required this.onOpenLibrary});

  final VoidCallback onOpenLibrary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Completaste todas las aventuras disponibles',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Pronto habrá nuevos mundos para explorar.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            PillButton(
              label: 'Ver mis logros',
              icon: Icons.emoji_events_rounded,
              onPressed: onOpenLibrary,
            ),
          ],
        ),
      ),
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      width: double.infinity,
      color: color.withValues(alpha: 0.15),
      alignment: Alignment.center,
      child: Icon(Icons.forest_rounded, size: 48, color: color),
    );
  }
}
