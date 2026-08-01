/// Home-screen view of the child's progress. Trimmed down from the full
/// local progress shape in `.local/contracts.md` (§8 Progreso local) to just
/// what Inicio needs to show. Mocked for now — Paul's real progress storage
/// can populate the same fields later without changing this screen.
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
}
