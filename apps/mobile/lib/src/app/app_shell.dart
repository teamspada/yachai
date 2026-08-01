import 'package:flutter/material.dart';

import '../core/widgets/profile_avatar.dart';
import '../core/widgets/yachai_logo.dart';
import '../features/home/home_screen.dart';
import '../features/library/library_screen.dart';
import '../features/onboarding/avatar_catalog.dart';
import '../features/onboarding/profile_scope.dart';
import '../features/route/world_selector_screen.dart';
import 'router.dart';

/// Main shell: top bar with the profile avatar and the bottom navigation.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _goToTab(int index) => setState(() => _selectedIndex = index);

  @override
  Widget build(BuildContext context) {
    final profile = ProfileScope.of(context).profile;
    final avatar = profile == null ? null : avatarById(profile.avatarId);

    final tabs = [
      HomeScreen(
        onOpenRoute: () => _goToTab(1),
        onOpenLibrary: () => _goToTab(2),
      ),
      const WorldSelectorScreen(),
      const LibraryScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            YachaiLogo(size: 32),
            SizedBox(width: 10),
            Text('YachAI'),
          ],
        ),
        actions: [
          if (avatar != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Tooltip(
                message: 'Tu perfil',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.profile),
                  child: ProfileAvatar(
                    color: avatar.color,
                    imageAsset: avatar.imageAsset,
                    size: 36,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _goToTab,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: 'Ruta'),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_rounded),
            label: 'Biblioteca',
          ),
        ],
      ),
    );
  }
}
