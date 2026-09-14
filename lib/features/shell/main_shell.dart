import 'package:flutter/material.dart';
import 'package:streammatch/core/theme/app_theme.dart';
import 'package:streammatch/features/home/home_screen.dart';
import 'package:streammatch/features/mood/mood_screen.dart';
import 'package:streammatch/features/watchlist/watchlist_screen.dart';
import 'package:streammatch/features/profile/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: switch (_currentIndex) {
        0 => const HomeScreen(),
        1 => const MoodScreen(),
        2 => const WatchlistScreen(),
        3 => const ProfileScreen(),
        _ => const HomeScreen(),
      },
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.border, width: 0.5)),
        ),
        child: NavigationBar(
          backgroundColor: AppTheme.bgCard,
          selectedIndex: _currentIndex,
          onDestinationSelected: (i) => setState(() => _currentIndex = i),
          indicatorColor: AppTheme.accent.withOpacity(0.15),
          height: 64,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded, color: AppTheme.accent),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_awesome_outlined),
              selectedIcon: Icon(Icons.auto_awesome_rounded, color: AppTheme.accent),
              label: 'Mood AI',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_border_rounded),
              selectedIcon: Icon(Icons.bookmark_rounded, color: AppTheme.accent),
              label: 'Watchlist',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded, color: AppTheme.accent),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
