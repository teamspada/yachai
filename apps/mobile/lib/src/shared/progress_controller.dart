import 'package:flutter/foundation.dart';

import '../core/storage/progress_local_storage.dart';
import 'content_repository.dart';
import 'models/content_models.dart';
import 'models/progress_state.dart';

/// Persistencia de progreso. La implementación en memoria sirve para la demo;
/// Paul puede enchufar una implementación con disco sin tocar pantallas.
abstract class ProgressRepository {
  Future<ProgressState> load();

  Future<void> save(ProgressState state);
}

/// Implementación volátil: el progreso vive solo mientras corre la app.
class InMemoryProgressRepository implements ProgressRepository {
  InMemoryProgressRepository({ProgressState? initialState})
    : _state = initialState ?? ProgressState(profileId: 'profile_demo_01');

  ProgressState _state;

  @override
  Future<ProgressState> load() async => _state;

  @override
  Future<void> save(ProgressState state) async => _state = state;
}

/// Persists progress on the device so rewards survive application restarts.
class LocalProgressRepository implements ProgressRepository {
  LocalProgressRepository({ProgressLocalStorage? storage})
    : _storage = storage ?? ProgressLocalStorage();

  final ProgressLocalStorage _storage;

  @override
  Future<ProgressState> load() async {
    final json = await _storage.readProgress();
    return json == null
        ? ProgressState(profileId: 'profile_demo_01')
        : ProgressState.fromJson(json);
  }

  @override
  Future<void> save(ProgressState state) =>
      _storage.writeProgress(state.toJson());
}

/// Resultado de completar una fase, para que la UI sepa qué celebrar.
class PhaseCompletionResult {
  const PhaseCompletionResult({
    required this.levelCompleted,
    required this.worldCompleted,
    this.starsEarned = 0,
    this.pointsEarned = 0,
    this.medal,
  });

  final bool levelCompleted;
  final bool worldCompleted;
  final int starsEarned;
  final int pointsEarned;
  final CompletionReward? medal;
}

/// Estado de progreso observable por las pantallas.
///
/// [completePhase] cascadea: fase → nivel (otorga estrellas y puntos) →
/// mundo (otorga medalla).
class ProgressController extends ChangeNotifier {
  ProgressController({ProgressRepository? repository})
    : _repository = repository ?? InMemoryProgressRepository();

  static final ProgressController instance = ProgressController();

  ProgressRepository _repository;
  ProgressState _state = ProgressState(profileId: 'profile_demo_01');

  ProgressState get state => _state;

  /// Permite inyectar otra persistencia (p. ej. disco) antes de [load].
  set repository(ProgressRepository repository) => _repository = repository;

  Future<void> load() async {
    _state = await _repository.load();
    notifyListeners();
  }

  bool isPhaseCompleted(String phaseId) =>
      _state.completedPhases.contains(phaseId);

  bool isLevelCompleted(String levelId) =>
      _state.completedLevels.contains(levelId);

  bool isWorldCompleted(String worldId) =>
      _state.completedWorlds.contains(worldId);

  /// Un nivel está desbloqueado si es el primero o el anterior está completo.
  bool isLevelUnlocked(World world, Level level) {
    final index = world.levels.indexWhere((l) => l.id == level.id);
    if (index <= 0) return true;
    return isLevelCompleted(world.levels[index - 1].id);
  }

  /// Estrellas ganadas en un nivel (todo o nada en el mock).
  int starsForLevel(Level level) =>
      isLevelCompleted(level.id) ? level.reward.maxStars : 0;

  /// Primer nivel del mundo que aún no está completado, o null si terminó.
  Level? firstPendingLevel(World world) {
    for (final level in world.levels) {
      if (!isLevelCompleted(level.id)) return level;
    }
    return null;
  }

  /// Primera fase del nivel que aún no está completada, o null si terminó.
  Phase? firstPendingPhase(Level level) {
    for (final phase in level.phases) {
      if (!isPhaseCompleted(phase.id)) return phase;
    }
    return null;
  }

  /// Actualiza la racha de días seguidos comparando el día de la última
  /// actividad con hoy. Debe llamarse **antes** de pisar [ProgressState.updatedAt],
  /// que es de dónde sale la fecha de la actividad anterior.
  void _updateStreak() {
    final today = _dayOnly(DateTime.now());
    final lastActive = _dayOnly(_state.updatedAt);
    final daysApart = today.difference(lastActive).inDays;

    if (_state.streakDays == 0 || daysApart > 1) {
      _state.streakDays = 1;
    } else if (daysApart == 1) {
      _state.streakDays += 1;
    }
    // daysApart == 0: ya practicó hoy, la racha se mantiene.
  }

  static DateTime _dayOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  Future<PhaseCompletionResult> completePhase({
    required String worldId,
    required String levelId,
    required String phaseId,
  }) async {
    final content = ContentRepository.instance;
    final world = content.worldById(worldId);
    final level = content.levelById(worldId, levelId);

    if (!_state.completedPhases.contains(phaseId)) {
      _state.completedPhases.add(phaseId);
    }
    _state.activeWorldId = worldId;
    _state.lastLevelId = levelId;
    _state.lastPhaseId = phaseId;

    var starsEarned = 0;
    var pointsEarned = 0;
    var levelCompleted = false;
    var worldCompleted = false;
    CompletionReward? medal;

    final levelDone = level.phases.every(
      (p) => _state.completedPhases.contains(p.id),
    );
    if (levelDone && !_state.completedLevels.contains(levelId)) {
      levelCompleted = true;
      _state.completedLevels.add(levelId);
      starsEarned = level.reward.maxStars;
      pointsEarned = level.reward.points;
      _state.totalStars += starsEarned;
      _state.totalPoints += pointsEarned;
    }

    final worldDone = world.levels.every(
      (l) => _state.completedLevels.contains(l.id),
    );
    if (worldDone && !_state.completedWorlds.contains(worldId)) {
      worldCompleted = true;
      _state.completedWorlds.add(worldId);
      medal = world.completionReward;
      _state.medals.add(medal.medalId);
      _state.totalPoints += medal.points;
      pointsEarned += medal.points;
    }

    _updateStreak();
    _state.updatedAt = DateTime.now();
    await _repository.save(_state);
    notifyListeners();

    return PhaseCompletionResult(
      levelCompleted: levelCompleted,
      worldCompleted: worldCompleted,
      starsEarned: starsEarned,
      pointsEarned: pointsEarned,
      medal: medal,
    );
  }
}
