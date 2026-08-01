import 'package:flutter/material.dart';

import '../features/route/level_screen.dart';
import '../features/route/phase_mock_screen.dart';
import '../features/route/route_models.dart';
import '../features/route/world_map_screen.dart';
import '../features/route/world_selector_screen.dart';

/// Nombres de ruta centralizados. El shell con BottomNavBar (Anjali) monta
/// [route] como la tab "Ruta"; el resto cuelga de ahí.
abstract final class AppRoutes {
  static const route = '/route';
  static const world = '/route/world';
  static const level = '/route/level';
  static const phase = '/route/phase';
}

Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    case AppRoutes.route:
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => const WorldSelectorScreen(),
      );
    case AppRoutes.world:
      final args = settings.arguments as WorldMapArgs;
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => WorldMapScreen(worldId: args.worldId),
      );
    case AppRoutes.level:
      final args = settings.arguments as LevelArgs;
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => LevelScreen(
          worldId: args.worldId,
          levelId: args.levelId,
        ),
      );
    case AppRoutes.phase:
      // Swap futuro: cambiar PhaseMockScreen por la pantalla real de
      // learning_session sin tocar nada más (los args son solo IDs).
      final args = settings.arguments as PhaseArgs;
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => PhaseMockScreen(
          worldId: args.worldId,
          levelId: args.levelId,
          phaseId: args.phaseId,
        ),
      );
  }
  return null;
}
