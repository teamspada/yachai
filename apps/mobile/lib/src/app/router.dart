import 'package:flutter/material.dart';

import '../features/onboarding/profile_setup_screen.dart';
import '../features/onboarding/welcome_screen.dart';
import 'app_shell.dart';

/// Named routes for the app. `AppRoot` (in `app.dart`) decides the initial
/// screen (welcome vs shell) reactively based on profile state; these named
/// routes cover the rest of the navigation, and are the place where other
/// features (route/, learning_session/) can register their own screens later.
class AppRoutes {
  AppRoutes._();

  static const welcome = '/welcome';
  static const profileSetup = '/onboarding/profile';
  static const shell = '/shell';
}

Map<String, WidgetBuilder> buildAppRoutes() => {
      AppRoutes.welcome: (_) => const WelcomeScreen(),
      AppRoutes.profileSetup: (_) => const ProfileSetupScreen(),
      AppRoutes.shell: (_) => const AppShell(),
    };
