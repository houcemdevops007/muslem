import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../adhkar/adhkar_screen.dart';
import '../home/home_screen.dart';
import '../more/more_screen.dart';
import '../prayer/prayer_screen.dart';
import '../quran/surah_list_screen.dart';

/// Navigation basse à cinq entrées ; elle s'inverse automatiquement en arabe.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pages = [
      HomeScreen(onOpenTab: _go),
      const SurahListScreen(),
      const PrayerScreen(),
      const AdhkarScreen(),
      const MoreScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: l.navHome),
          NavigationDestination(icon: const Icon(Icons.menu_book_outlined), selectedIcon: const Icon(Icons.menu_book), label: l.navQuran),
          NavigationDestination(icon: const Icon(Icons.access_time), selectedIcon: const Icon(Icons.access_time_filled), label: l.navPrayer),
          NavigationDestination(icon: const Icon(Icons.auto_awesome_outlined), selectedIcon: const Icon(Icons.auto_awesome), label: l.navAdhkar),
          NavigationDestination(icon: const Icon(Icons.grid_view_outlined), selectedIcon: const Icon(Icons.grid_view), label: l.navMore),
        ],
      ),
    );
  }
}
