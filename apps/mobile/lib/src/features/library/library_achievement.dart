import '../../shared/models/progress_state.dart';

class LibraryAchievement {
  const LibraryAchievement({
    required this.title,
    required this.description,
    required this.emoji,
    required this.unlocked,
  });

  final String title;
  final String description;
  final String emoji;
  final bool unlocked;
}

List<LibraryAchievement> achievementsFor(ProgressState progress) => [
  LibraryAchievement(
    title: 'Primer paso',
    description: 'Completa tu primera fase.',
    emoji: '🌱',
    unlocked: progress.completedPhases.isNotEmpty,
  ),
  LibraryAchievement(
    title: 'Lector constante',
    description: 'Completa un nivel.',
    emoji: '📖',
    unlocked: progress.completedLevels.isNotEmpty,
  ),
  LibraryAchievement(
    title: 'Cazador de estrellas',
    description: 'Consigue al menos 3 estrellas.',
    emoji: '⭐',
    unlocked: progress.totalStars >= 3,
  ),
  LibraryAchievement(
    title: 'Guardián de historias',
    description: 'Completa un mundo y gana su medalla.',
    emoji: '🏅',
    unlocked: progress.medals.isNotEmpty,
  ),
];
