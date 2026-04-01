import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seedsower_ai/features/ai_pipeline/presentation/providers/pipeline_providers.dart';
import 'package:seedsower_ai/features/conversation/presentation/screens/chat_screen.dart';
import 'package:seedsower_ai/features/farm/presentation/screens/farm_screen.dart';
import 'package:seedsower_ai/features/missions/presentation/screens/mission_list_screen.dart';
import 'package:seedsower_ai/l10n/app_localizations.dart';

/// Tab indices for [MainShell].
abstract final class ShellTab {
  static const int farm = 0;
  static const int missions = 1;
  static const int chat = 2;
}

/// Controls which tab [MainShell] displays. Use [ShellTab] constants as values.
class ShellTabNotifier extends Notifier<int> {
  @override
  int build() => ShellTab.farm;

  void setTab(int index) => state = index;
}

final shellTabProvider = NotifierProvider<ShellTabNotifier, int>(
  ShellTabNotifier.new,
);

/// Shell screen with a bottom navigation bar for the 3 main tabs.
///
/// Triggers an SLM preload (via [slmWarmupProvider]) as soon as the shell
/// mounts. The user typically lands on the Farm tab after onboarding, so the
/// ~60-120 s SLM cold start overlaps with the first moments of farm browsing,
/// and the Chat tab feels instant on turn 1.
///
/// The Scan feature has been merged into the Chat tab — users can take photos
/// directly from the chat input area.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  @override
  void initState() {
    super.initState();
    // Apply initialIndex if the shell was opened with a specific tab.
    if (widget.initialIndex != ShellTab.farm) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(shellTabProvider.notifier).setTab(widget.initialIndex);
      });
    }
    // Kick off SLM preload in the background. Reading the provider is all
    // that's needed — slmWarmupProvider internally unawait's the transition.
    // Deferred to after first frame so the Farm tab can paint first.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(slmWarmupProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentIndex = ref.watch(shellTabProvider);

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: const [
          FarmScreen(),
          MissionListScreen(),
          ChatScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          ref.read(shellTabProvider.notifier).setTab(index);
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
        ],
      ),
    );
  }
}
