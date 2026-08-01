import '../../shared/content_repository.dart';
import '../../shared/models/content_models.dart';
import '../../shared/progress_controller.dart';

/// En qué momento del viaje está el niño. Inicio se adapta a cada estado.
enum HomeStage {
  /// Todavía no completó ninguna fase.
  fresh,

  /// Tiene una fase pendiente a la cual volver.
  inProgress,

  /// Completó todo el contenido disponible.
  allComplete,
}

/// Proyección del progreso para la pantalla de Inicio.
///
/// A propósito no lleva estrellas, puntos ni medallas: ese resumen vive en la
/// Biblioteca. Inicio responde una sola pregunta, "¿qué hago ahora?", así que
/// solo carga lo necesario para retomar la actividad pendiente.
class HomeProgress {
  const HomeProgress({
    required this.stage,
    required this.streakDays,
    this.worldId,
    this.worldTitle,
    this.worldTheme,
    this.levelId,
    this.levelTitle,
    this.levelImage,
    this.phasesCompleted = 0,
    this.phasesTotal = 0,
    this.lastParagraph,
  });

  final HomeStage stage;
  final int streakDays;

  /// Mundo y nivel pendientes. Nulos cuando [stage] no es [HomeStage.inProgress].
  final String? worldId;
  final String? worldTitle;
  final WorldTheme? worldTheme;
  final String? levelId;
  final String? levelTitle;
  final String? levelImage;
  final int phasesCompleted;
  final int phasesTotal;

  /// Párrafo de la última fase completada, para retomar el hilo del cuento.
  /// Nulo si todavía no completó ninguna.
  final String? lastParagraph;

  /// Hay un nivel pendiente que abrir. Vale tanto para quien empieza de cero
  /// como para quien retoma: en ambos casos el botón lleva al mismo sitio.
  bool get canContinue => worldId != null && levelId != null;

  factory HomeProgress.fromController({
    required ProgressController progress,
    required ContentRepository content,
  }) {
    final state = progress.state;
    final worlds = content.worlds;
    final lastParagraph = _lastParagraph(state.lastPhaseId, worlds);

    if (worlds.isEmpty) {
      return HomeProgress(
        stage: HomeStage.fresh,
        streakDays: state.streakDays,
        lastParagraph: lastParagraph,
      );
    }

    // El mundo activo, o el primero que aún tenga niveles pendientes.
    final world = _activeWorld(state.activeWorldId, worlds, progress);
    final level = world == null ? null : progress.firstPendingLevel(world);

    if (world == null || level == null) {
      return HomeProgress(
        stage: HomeStage.allComplete,
        streakDays: state.streakDays,
        worldTitle: worlds.last.title,
        lastParagraph: lastParagraph,
      );
    }

    final phasesCompleted = level.phases
        .where((phase) => progress.isPhaseCompleted(phase.id))
        .length;

    return HomeProgress(
      stage: state.completedPhases.isEmpty
          ? HomeStage.fresh
          : HomeStage.inProgress,
      streakDays: state.streakDays,
      worldId: world.id,
      worldTitle: world.title,
      worldTheme: world.theme,
      levelId: level.id,
      levelTitle: 'Nivel ${level.order} · ${level.title}',
      levelImage: level.mapImage.isEmpty ? null : contentAsset(level.mapImage),
      phasesCompleted: phasesCompleted,
      phasesTotal: level.phases.length,
      lastParagraph: lastParagraph,
    );
  }

  /// Mundo activo del estado; si ya está completo o no existe, el primero que
  /// tenga niveles pendientes. Null si el niño terminó todo el contenido.
  static World? _activeWorld(
    String? activeWorldId,
    List<World> worlds,
    ProgressController progress,
  ) {
    for (final world in worlds) {
      if (world.id == activeWorldId && progress.firstPendingLevel(world) != null) {
        return world;
      }
    }
    for (final world in worlds) {
      if (progress.firstPendingLevel(world) != null) return world;
    }
    return null;
  }

  static String? _lastParagraph(String? lastPhaseId, List<World> worlds) {
    if (lastPhaseId == null) return null;
    for (final world in worlds) {
      for (final level in world.levels) {
        for (final phase in level.phases) {
          if (phase.id == lastPhaseId) return phase.paragraph;
        }
      }
    }
    return null;
  }
}
