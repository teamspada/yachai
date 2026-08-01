import 'package:flutter/material.dart';

import '../../app/theme.dart';
import 'home_progress_model.dart';

class YachiGreetingCard extends StatelessWidget {
  const YachiGreetingCard({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: YachaiColors.primary,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text('🐹', style: TextStyle(fontSize: 28)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('¡Hola, $name!', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Soy Yachi. ¿Listo para seguir practicando?',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProgressSummaryCard extends StatelessWidget {
  const ProgressSummaryCard({super.key, required this.progress});

  final HomeProgress progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(progress.worldTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(progress.levelTitle, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(progress.phaseProgressLabel, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 16),
            Row(
              children: [
                StatChip(emoji: '⭐', label: 'Estrellas', value: '${progress.totalStars}'),
                const SizedBox(width: 12),
                StatChip(emoji: '🏆', label: 'Puntos', value: '${progress.totalPoints}'),
                const SizedBox(width: 12),
                StatChip(emoji: '🔥', label: 'Racha', value: '${progress.streakDays}d'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class StatChip extends StatelessWidget {
  const StatChip({super.key, required this.emoji, required this.label, required this.value});

  final String emoji;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: YachaiColors.background,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(value, style: theme.textTheme.titleLarge),
            Text(label, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
