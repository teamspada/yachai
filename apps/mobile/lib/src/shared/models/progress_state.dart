class ProgressState {
  ProgressState({
    required this.profileId,
    this.activeWorldId,
    this.lastLevelId,
    this.lastPhaseId,
    List<String>? completedPhases,
    List<String>? completedLevels,
    List<String>? completedWorlds,
    this.totalPoints = 0,
    this.totalStars = 0,
    List<String>? medals,
    DateTime? updatedAt,
  })  : completedPhases = completedPhases ?? [],
        completedLevels = completedLevels ?? [],
        completedWorlds = completedWorlds ?? [],
        medals = medals ?? [],
        updatedAt = updatedAt ?? DateTime.now();

  final String profileId;
  String? activeWorldId;
  String? lastLevelId;
  String? lastPhaseId;
  final List<String> completedPhases;
  final List<String> completedLevels;
  final List<String> completedWorlds;
  int totalPoints;
  int totalStars;
  final List<String> medals;
  DateTime updatedAt;
}
