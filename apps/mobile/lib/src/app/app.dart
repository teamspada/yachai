import 'package:flutter/material.dart';

import '../features/onboarding/profile_controller.dart';
import '../features/onboarding/profile_scope.dart';
import '../features/onboarding/welcome_screen.dart';
import 'app_shell.dart';
import 'router.dart';
import 'theme.dart';

class YachAiApp extends StatefulWidget {
  const YachAiApp({super.key, ProfileController? profileController})
      // ignore: prefer_initializing_formals
      : _profileController = profileController;

  final ProfileController? _profileController;

  @override
  State<YachAiApp> createState() => _YachAiAppState();
}

class _YachAiAppState extends State<YachAiApp> {
  late final ProfileController _profileController;

  @override
  void initState() {
    super.initState();
    _profileController = widget._profileController ?? ProfileController();
    _profileController.load();
  }

  @override
  void dispose() {
    _profileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ProfileScope(
      controller: _profileController,
      child: MaterialApp(
        title: 'YachAI',
        debugShowCheckedModeBanner: false,
        theme: buildYachaiTheme(),
        routes: buildAppRoutes(),
        home: const AppRoot(),
      ),
    );
  }
}

/// Decides the initial screen based on profile state: a splash while
/// loading, Welcome if there's no local profile yet, or the shell if there is.
class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ProfileScope.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.isLoading) {
          return const _SplashScreen();
        }
        return controller.hasProfile ? const AppShell() : const WelcomeScreen();
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
