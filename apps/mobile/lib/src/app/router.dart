import 'package:flutter/material.dart';

import '../core/audio/recorder.dart';
import '../core/networking/learning_api_client.dart';
import '../features/onboarding/profile_setup_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/learning_session/learning_session_bootstrap.dart';
import '../features/learning_session/learning_session_route_screen.dart';
import '../features/route/level_screen.dart';
import '../features/route/route_models.dart';
import '../features/route/world_map_screen.dart';
import '../features/route/world_selector_screen.dart';
import 'app_shell.dart';

abstract final class AppRoutes {
  static const welcome = '/welcome';
  static const profileSetup = '/onboarding/profile';
  static const shell = '/shell';
  static const profile = '/profile';
  static const route = '/route';
  static const world = '/route/world';
  static const level = '/route/level';
  static const phase = '/route/phase';
}

Map<String, WidgetBuilder> buildAppRoutes() => {
  AppRoutes.welcome: (_) => const WelcomeScreen(),
  AppRoutes.profileSetup: (_) => const ProfileSetupScreen(),
  AppRoutes.shell: (_) => const AppShell(),
  AppRoutes.profile: (_) => const ProfileScreen(),
};

Route<dynamic>? onGenerateRoute(
  RouteSettings settings, {
  LearningApiClient? learningApiClient,
  AnswerRecorder Function()? recorderFactory,
}) {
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
        builder: (_) =>
            LevelScreen(worldId: args.worldId, levelId: args.levelId),
      );
    case AppRoutes.phase:
      final args = settings.arguments as PhaseArgs;
      return MaterialPageRoute(
        settings: settings,
        builder: (_) => LearningSessionRouteScreen(
          worldId: args.worldId,
          levelId: args.levelId,
          phaseId: args.phaseId,
          apiClient:
              learningApiClient ?? LearningSessionBootstrap.createApiClient(),
          recorder: (recorderFactory ?? LearningSessionBootstrap.createRecorder)
              .call(),
          speaker: LearningSessionBootstrap.createSpeaker(),
        ),
      );
  }
  return null;
}
