/// Estado visual de un nodo de nivel en el mapa de la Ruta.
enum LevelNodeStatus { locked, unlocked, completed }

/// Argumentos de navegación. Solo IDs: cada pantalla resuelve el contenido
/// contra [ContentRepository], así el swap del mock por la sesión real de
/// aprendizaje es un cambio de una línea en el router.
class WorldMapArgs {
  const WorldMapArgs({required this.worldId});

  final String worldId;
}

class LevelArgs {
  const LevelArgs({required this.worldId, required this.levelId});

  final String worldId;
  final String levelId;
}

class PhaseArgs {
  const PhaseArgs({
    required this.worldId,
    required this.levelId,
    required this.phaseId,
  });

  final String worldId;
  final String levelId;
  final String phaseId;
}
