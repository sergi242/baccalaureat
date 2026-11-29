import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../online/ui/tournament_screens.dart';
import '../../state/profile_controller.dart';
import '../helpers.dart';
import '../widgets/nav_bar.dart';
import 'challenges_tab.dart';
import 'community_tab.dart';
import 'home_tab.dart';
import 'profile_tab.dart';

/// The app's frame: five sections behind a fixed bottom bar with a raised
/// Play button. Each section keeps its own navigation stack, so its screens
/// open above the page but under the bar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  // Order of the stack: profile, challenges, tournaments, community, play.
  int _index = AppNavBar.playIndex;
  final _navKeys = List.generate(5, (_) => GlobalKey<NavigatorState>());

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final missions = context.watch<ProfileController>().missionsToClaim;
    final roots = <Widget>[
      const ProfileTab(),
      const ChallengesTab(),
      const TournamentsTab(),
      const CommunityTab(),
      const HomeTab(),
    ];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = _navKeys[_index].currentState;
        if (nav != null && await nav.maybePop()) return;
        if (_index != AppNavBar.playIndex) {
          setState(() => _index = AppNavBar.playIndex);
        }
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _index,
            children: [
              for (final (i, root) in roots.indexed)
                Navigator(
                  key: _navKeys[i],
                  onGenerateRoute: (_) =>
                      MaterialPageRoute<void>(builder: (_) => root),
                ),
            ],
          ),
        ),
        bottomNavigationBar: AppNavBar(
          index: _index,
          playLabel: l.navPlay,
          onTap: (i) {
            if (i == _index) {
              _navKeys[i].currentState?.popUntil((r) => r.isFirst);
            } else {
              setState(() => _index = i);
            }
          },
          items: [
            NavItem(
              label: l.navProfile,
              icon: Icons.person_outline_rounded,
              selectedIcon: Icons.person_rounded,
            ),
            NavItem(
              label: l.challenges,
              icon: Icons.emoji_events_outlined,
              selectedIcon: Icons.emoji_events_rounded,
              badge: missions,
            ),
            NavItem(
              label: l.navTournaments,
              icon: Icons.account_tree_outlined,
              selectedIcon: Icons.account_tree_rounded,
            ),
            NavItem(
              label: l.navCommunity,
              icon: Icons.groups_outlined,
              selectedIcon: Icons.groups_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
