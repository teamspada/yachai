import 'package:flutter/material.dart';

import '../core/widgets/coming_soon_screen.dart';
import '../core/widgets/profile_avatar.dart';
import '../features/home/home_screen.dart';
import '../features/onboarding/avatar_catalog.dart';
import '../features/onboarding/profile_scope.dart';

/// Main shell: top bar with the profile avatar and the bottom navigation
/// (Inicio, Ruta, Biblioteca). Ruta and Biblioteca show a generic
/// placeholder until Diego/Paul wire up their real screens.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _goToTab(int index) => setState(() => _selectedIndex = index);

  void _showProfileSheet(BuildContext context) {
    final profile = ProfileScope.of(context).profile;
    if (profile == null) return;
    final avatar = avatarById(profile.avatarId);
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ProfileAvatar(color: avatar.color, emoji: avatar.emoji, size: 72),
            const SizedBox(height: 16),
            Text(profile.name, style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ProfileScope.of(context).profile;
    final avatar = profile == null ? null : avatarById(profile.avatarId);

    final tabs = [
      HomeScreen(onContinue: () => _goToTab(1)),
      const ComingSoonScreen(
        title: 'Ruta',
        message: 'Muy pronto podrás elegir tu mundo y avanzar por los niveles.',
      ),
      const ComingSoonScreen(
        title: 'Biblioteca',
        message: 'Aquí verás tus mundos completados, estrellas y medallas.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('YachAI'),
        actions: [
          if (avatar != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: GestureDetector(
                onTap: () => _showProfileSheet(context),
                child: ProfileAvatar(color: avatar.color, emoji: avatar.emoji, size: 36),
              ),
            ),
        ],
      ),
      body: IndexedStack(index: _selectedIndex, children: tabs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _goToTab,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: 'Ruta'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book_rounded), label: 'Biblioteca'),
        ],
      ),
    );
  }
}
