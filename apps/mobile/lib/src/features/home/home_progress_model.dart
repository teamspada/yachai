import '../../shared/models/content_models.dart';
import '../../shared/models/progress_state.dart';

/// Home-screen projection of the locally persisted progress.
class HomeProgress {
  const HomeProgress({
    required this.worldTitle,
    required this.levelTitle,
    required this.phaseProgressLabel,
    required this.totalStars,
    required this.totalPoints,
    required this.streakDays,
  });

  final String worldTitle;
  final String levelTitle;
  final String phaseProgressLabel;
  final int totalStars;
  final int totalPoints;
  final int streakDays;

  factory HomeProgress.fromState({
    required ProgressState state,
    required List<World> worlds,
  }) {
    if (worlds.isEmpty) {
      return HomeProgress(
        worldTitle: 'Tu primera aventura',
        levelTitle: 'Elige un mundo en la Ruta',
        phaseProgressLabel: 'Aún no hay fases disponibles',
        totalStars: state.totalStars,
        totalPoints: state.totalPoints,
        streakDays: state.streakDays,
      );
    }

    final world = worlds.firstWhere(
      (candidate) => candidate.id == state.activeWorldId,
      orElse: () => worlds.first,
    );
    final level = world.levels.firstWhere(
      (candidate) => candidate.id == state.lastLevelId,
      orElse: () => world.levels.first,
    );
    final completedPhases = level.phases
        .where((phase) => state.completedPhases.contains(phase.id))
        .length;

    return HomeProgress(
      worldTitle: world.title,
      levelTitle: 'Nivel ${level.order} · ${level.title}',
      phaseProgressLabel:
          '$completedPhases de ${level.phases.length} fases completadas',
      totalStars: state.totalStars,
      totalPoints: state.totalPoints,
      streakDays: state.streakDays,
    );
  }
}
