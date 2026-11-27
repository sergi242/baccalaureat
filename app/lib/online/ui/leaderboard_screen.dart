import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/neon.dart';
import '../online_session.dart';
import 'online_gate.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  String _scope = 'global';
  String _period = 'season';
  Map<String, dynamic>? _data;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final d = await context.read<OnlineSession>().leaderboard(
        _scope,
        _period,
      );
      if (mounted) setState(() => _data = d);
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final entries = ((_data?['entries'] as List?) ?? const [])
        .cast<Map<String, dynamic>>();
    final me = _data?['me'] as Map<String, dynamic>?;
    final myId = context.read<OnlineSession>().me?.id;
    return Scaffold(
      appBar: AppBar(title: Text(l.leaderboards)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'global',
                  label: Text(l.lbGlobal),
                  icon: const Icon(Icons.public_rounded),
                ),
                ButtonSegment(
                  value: 'country',
                  label: Text(l.lbCountry),
                  icon: Text(flagOf(context.read<OnlineSession>().me?.country)),
                ),
                ButtonSegment(
                  value: 'friends',
                  label: Text(l.friends),
                  icon: const Icon(Icons.group_rounded),
                ),
              ],
              selected: {_scope},
              showSelectedIcon: false,
              onSelectionChanged: (v) {
                _scope = v.first;
                _load();
              },
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: Text('${l.lbSeason} ${_data?['season'] ?? ''}'),
                selected: _period == 'season',
                onSelected: (_) {
                  _period = 'season';
                  _load();
                },
              ),
              ChoiceChip(
                label: Text(l.lbAllTime),
                selected: _period == 'all',
                onSelected: (_) {
                  _period = 'all';
                  _load();
                },
              ),
            ],
          ),
          if (me != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Pill(l.yourRank(me['rank'] as int), color: AppColors.cyan),
            ),
          Expanded(
            child: _loading && _data == null
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: entries.isEmpty
                        ? ListView(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(40),
                                child: Text(
                                  l.noEntries,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: entries.length,
                            itemBuilder: (context, i) {
                              final e = entries[i];
                              final u = e['user'] as Map<String, dynamic>;
                              final rank = e['rank'] as int;
                              final isMe = u['id'] == myId;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: GlassCard(
                                  glow: isMe
                                      ? AppColors.cyan
                                      : (rank == 1 ? AppColors.amber : null),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 34,
                                        child: Text(
                                          rank <= 3
                                              ? ['🥇', '🥈', '🥉'][rank - 1]
                                              : '$rank',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                      ),
                                      AvatarBubble(
                                        u['avatar'] as String,
                                        size: 36,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              '${u['name']}  ${flagOf(u['country'] as String?)}',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w800,
                                                color: isMe
                                                    ? AppColors.cyan
                                                    : null,
                                              ),
                                            ),
                                            Text(
                                              l.winsGames(
                                                e['wins'] as int,
                                                e['games'] as int,
                                              ),
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        l.points(e['points'] as int),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }
}
