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
    this.streakDays = 0,
    DateTime? updatedAt,
  }) : completedPhases = completedPhases ?? [],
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
  int streakDays;
  DateTime updatedAt;

  factory ProgressState.fromJson(Map<String, dynamic> json) => ProgressState(
    profileId: json['profile_id'] as String? ?? 'profile_demo_01',
    activeWorldId: json['active_world_id'] as String?,
    lastLevelId: json['last_level_id'] as String?,
    lastPhaseId: json['last_phase_id'] as String?,
    completedPhases: _stringList(json['completed_phases']),
    completedLevels: _stringList(json['completed_levels']),
    completedWorlds: _stringList(json['completed_worlds']),
    totalPoints: json['total_points'] as int? ?? 0,
    totalStars: json['total_stars'] as int? ?? 0,
    medals: _stringList(json['medals']),
    streakDays: json['streak_days'] as int? ?? 0,
    updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
  );

  Map<String, dynamic> toJson() => {
    'profile_id': profileId,
    'active_world_id': activeWorldId,
    'last_level_id': lastLevelId,
    'last_phase_id': lastPhaseId,
    'completed_phases': completedPhases,
    'completed_levels': completedLevels,
    'completed_worlds': completedWorlds,
    'total_points': totalPoints,
    'total_stars': totalStars,
    'medals': medals,
    'streak_days': streakDays,
    'updated_at': updatedAt.toIso8601String(),
  };
}

List<String> _stringList(Object? value) =>
    value is List ? value.whereType<String>().toList() : <String>[];
