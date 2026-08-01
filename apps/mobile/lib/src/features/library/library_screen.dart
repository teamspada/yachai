import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../shared/content_repository.dart';
import '../../shared/models/content_models.dart';
import '../../shared/progress_controller.dart';
import '../../shared/widgets/star_row.dart';
import 'library_achievement.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key, this.progressController});

  final ProgressController? progressController;

  @override
  Widget build(BuildContext context) {
    final progress = progressController ?? ProgressController.instance;
    return SafeArea(
      child: ListenableBuilder(
        listenable: progress,
        builder: (context, _) {
          final state = progress.state;
          final achievements = achievementsFor(state);
          return ListView(
            key: const Key('library-scroll-view'),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                'Mi Biblioteca',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tus aventuras, recompensas y logros viven aquí.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              _RewardSummary(
                stars: state.totalStars,
                points: state.totalPoints,
                medals: state.medals.length,
              ),
              const SizedBox(height: 24),
              const _SectionTitle('Mundos'),
              const SizedBox(height: 10),
              for (final world in ContentRepository.instance.worlds) ...[
                _WorldProgressCard(world: world, progress: progress),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 12),
              const _SectionTitle('Logros'),
              const SizedBox(height: 10),
              for (final achievement in achievements) ...[
                _AchievementTile(achievement: achievement),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _RewardSummary extends StatelessWidget {
  const _RewardSummary({
    required this.stars,
    required this.points,
    required this.medals,
  });

  final int stars;
  final int points;
  final int medals;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: YachaiColors.primary.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
        child: Row(
          children: [
            _RewardStat(emoji: '⭐', label: 'Estrellas', value: stars),
            _RewardStat(emoji: '🏆', label: 'Puntos', value: points),
            _RewardStat(emoji: '🏅', label: 'Medallas', value: medals),
          ],
        ),
      ),
    );
  }
}

class _RewardStat extends StatelessWidget {
  const _RewardStat({
    required this.emoji,
    required this.label,
    required this.value,
  });

  final String emoji;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(
            '$value',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _WorldProgressCard extends StatelessWidget {
  const _WorldProgressCard({required this.world, required this.progress});

  final World world;
  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    final completedLevels = world.levels
        .where((level) => progress.isLevelCompleted(level.id))
        .length;
    final earnedStars = world.levels.fold<int>(
      0,
      (total, level) => total + progress.starsForLevel(level),
    );
    final maxStars = world.levels.fold<int>(
      0,
      (total, level) => total + level.reward.maxStars,
    );
    final completed = progress.isWorldCompleted(world.id);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    world.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _StatusChip(completed: completed),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: LinearProgressIndicator(
                value: world.levels.isEmpty
                    ? 0
                    : completedLevels / world.levels.length,
                minHeight: 10,
                backgroundColor: Colors.black12,
                color: world.theme.primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$completedLevels de ${world.levels.length} niveles',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                StarRow(earned: earnedStars, total: maxStars, size: 18),
              ],
            ),
            if (completed) ...[
              const Divider(height: 24),
              Row(
                children: [
                  const Text('🏅', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      world.completionReward.medalTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: completed
            ? YachaiColors.success.withValues(alpha: 0.15)
            : Colors.black.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        completed ? 'Completado' : 'En progreso',
        style: TextStyle(
          color: completed ? YachaiColors.success : Colors.black54,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.achievement});

  final LibraryAchievement achievement;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: achievement.unlocked ? 'Logro desbloqueado' : 'Logro bloqueado',
      child: Card(
        elevation: achievement.unlocked ? 2 : 0,
        child: Opacity(
          opacity: achievement.unlocked ? 1 : 0.55,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: achievement.unlocked
                  ? YachaiColors.tertiary.withValues(alpha: 0.25)
                  : Colors.black12,
              child: Text(
                achievement.unlocked ? achievement.emoji : '🔒',
                style: const TextStyle(fontSize: 20),
              ),
            ),
            title: Text(
              achievement.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(achievement.description),
            trailing: achievement.unlocked
                ? const Icon(
                    Icons.check_circle_rounded,
                    color: YachaiColors.success,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}
