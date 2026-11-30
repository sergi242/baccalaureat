import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../online/online_session.dart';
import '../../online/ui/account_screen.dart';
import '../../online/ui/friends_screen.dart';
import '../../online/ui/leaderboard_screen.dart';
import '../helpers.dart';
import '../widgets/states.dart';

/// Community: rankings and friends, one section at a time.
class CommunityTab extends StatefulWidget {
  const CommunityTab({super.key});

  @override
  State<CommunityTab> createState() => _CommunityTabState();
}

class _CommunityTabState extends State<CommunityTab> {
  int _pane = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        TabHeader(title: l.navCommunity, icon: 'globe'),
        Expanded(
          child: OnlineRequired(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: PillTabs(
                    labels: [l.navRanking, l.friends],
                    index: _pane,
                    onChanged: (i) => setState(() => _pane = i),
                  ),
                ),
                Expanded(
                  child: IndexedStack(
                    index: _pane,
                    children: const [
                      LeaderboardScreen(embedded: true),
                      _FriendsPane(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Friends need a real account: guests are invited to create one.
class _FriendsPane extends StatelessWidget {
  const _FriendsPane();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<OnlineSession>();
    if (!session.hasAccount) return const AccountRequiredView();
    return const FriendsScreen(embedded: true);
  }
}
