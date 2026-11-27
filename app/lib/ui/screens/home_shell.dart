import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

import 'package:provider/provider.dart';

import '../../state/profile_controller.dart';
import 'challenges_tab.dart';
import 'home_tab.dart';
import 'profile_tab.dart';
import 'ranking_tab.dart';
import 'settings_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tab,
          children: [
            HomeTab(onOpenChallenges: () => setState(() => _tab = 1)),
            const ChallengesTab(),
            const RankingTab(),
            const ProfileTab(),
            const SettingsTab(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l.navHome,
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible:
                  context.watch<ProfileController>().missionsToClaim > 0,
              label: Text(
                '${context.watch<ProfileController>().missionsToClaim}',
              ),
              child: const Icon(Icons.emoji_events_outlined),
            ),
            selectedIcon: const Icon(Icons.emoji_events_rounded),
            label: l.challenges,
          ),
          NavigationDestination(
            icon: const Icon(Icons.leaderboard_outlined),
            selectedIcon: const Icon(Icons.leaderboard_rounded),
            label: l.navRanking,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l.navProfile,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: l.navSettings,
          ),
        ],
      ),
    );
  }
}
