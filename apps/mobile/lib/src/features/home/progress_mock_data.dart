import 'home_progress_model.dart';

/// Mirrors the fixture in `.local/datasets.md` (progress.json): world
/// `bosque_magico`, level `bosque_magico_nivel_01`, phase 2 of 2, 2 stars,
/// 20 points, 1-day streak.
const mockHomeProgress = HomeProgress(
  worldTitle: 'El bosque mágico',
  levelTitle: 'Nivel 1 · La semilla viajera',
  phaseProgressLabel: 'Fase 2 de 2',
  totalStars: 2,
  totalPoints: 20,
  streakDays: 1,
);
