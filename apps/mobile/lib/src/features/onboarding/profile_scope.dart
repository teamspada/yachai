import 'package:flutter/widgets.dart';

import 'profile_controller.dart';

/// Exposes the app-wide [ProfileController] to descendants. Any screen
/// (Home, the shell's app bar, future Ruta/Biblioteca screens) can read the
/// current profile via `ProfileScope.of(context)`.
class ProfileScope extends InheritedNotifier<ProfileController> {
  const ProfileScope({super.key, required ProfileController controller, required super.child})
      : super(notifier: controller);

  static ProfileController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ProfileScope>();
    assert(scope != null, 'No ProfileScope found in context');
    return scope!.notifier!;
  }
}
