import 'dart:convert';

import 'package:flutter/services.dart';

import 'models/content_models.dart';

/// Carga y cachea el contenido estático de la app (mundos y previews).
///
/// Se carga una sola vez en `main()` antes de `runApp`; después las pantallas
/// leen de forma síncrona vía [worlds], [previews] y los helpers de búsqueda.
class ContentRepository {
  ContentRepository._();

  static final ContentRepository instance = ContentRepository._();

  List<World> _worlds = const [];
  List<WorldPreview> _previews = const [];
  bool _loaded = false;

  List<World> get worlds => _worlds;
  List<WorldPreview> get previews => _previews;

  Future<void> load() async {
    if (_loaded) return;
    final worldsRaw =
        await rootBundle.loadString('assets/content/worlds.json');
    final previewsRaw =
        await rootBundle.loadString('assets/content/world_previews.json');

    final worldsJson = jsonDecode(worldsRaw) as Map<String, dynamic>;
    _worlds = (worldsJson['worlds'] as List<dynamic>)
        .map((w) => World.fromJson(w as Map<String, dynamic>))
        .toList();

    final previewsJson = jsonDecode(previewsRaw) as Map<String, dynamic>;
    _previews = (previewsJson['worlds'] as List<dynamic>)
        .map((w) => WorldPreview.fromJson(w as Map<String, dynamic>))
        .toList();

    _loaded = true;
  }

  World worldById(String id) => _worlds.firstWhere((w) => w.id == id);

  Level levelById(String worldId, String levelId) =>
      worldById(worldId).levels.firstWhere((l) => l.id == levelId);

  Phase phaseById(String worldId, String levelId, String phaseId) =>
      levelById(worldId, levelId).phases.firstWhere((p) => p.id == phaseId);
}
