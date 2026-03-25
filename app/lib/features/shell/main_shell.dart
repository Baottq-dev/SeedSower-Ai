import 'package:flutter/material.dart';
import 'package:seedsower_ai/features/conversation/presentation/screens/chat_screen.dart';
import 'package:seedsower_ai/features/farm/presentation/screens/farm_screen.dart';
import 'package:seedsower_ai/features/missions/presentation/screens/mission_list_screen.dart';
import 'package:seedsower_ai/features/scan/presentation/screens/scan_screen.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Shell screen with a bottom navigation bar for the 3 main tabs.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex = widget.initialIndex;

  static const _screens = [
    FarmScreen(),
    MissionListScreen(),
    ChatScreen(),
    ScanScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.eco_outlined),
            selectedIcon: const Icon(Icons.eco),
            label: l10n.navFarm,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: l10n.navMissions,
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_outlined),
            selectedIcon: const Icon(Icons.chat),
            label: l10n.navChat,
          ),
          NavigationDestination(
            icon: const Icon(Icons.document_scanner_outlined),
            selectedIcon: const Icon(Icons.document_scanner),
            label: l10n.navScan,
          ),
        ],
      ),
    );
  }
}
