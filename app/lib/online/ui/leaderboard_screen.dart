import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/avatars.dart';
import '../../ui/widgets/neon.dart';
import '../online_session.dart';
import '../countries.dart';
import 'country_picker.dart';
import 'online_gate.dart';

/// Rankings of players or countries, by season, all time or today's
/// challenge.
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({
    super.key,
    this.initialScope = 'global',
    this.initialPeriod = 'season',
    this.embedded = false,
  });

  /// global | country | countries | friends
  final String initialScope;

  /// season | all | daily
  final String initialPeriod;

  /// Inside a tab: the body only, no app bar.
  final bool embedded;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late String _scope = widget.initialScope;
  late String _period = widget.initialPeriod;
  Map<String, dynamic>? _data;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final session = context.read<OnlineSession>();
    try {
      final d = _period == 'daily'
          ? await session.api!.get('daily/leaderboard', {
              'scope': _scope == 'friends' ? 'global' : _scope,
            }) as Map<String, dynamic>
          : await session.leaderboard(_scope, _period);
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
    final session = context.read<OnlineSession>();
    final entries = ((_data?['entries'] as List?) ?? const [])
        .cast<Map<String, dynamic>>();
    final countries = _scope == 'countries';
    final me = _data?['me'] as Map<String, dynamic>?;

    Widget scopeChip(String value, String label, Widget icon) => ChoiceChip(
      avatar: icon,
      label: Text(label),
      selected: _scope == value,
      showCheckmark: false,
      onSelected: (_) {
        _scope = value;
        _load();
      },
    );
    Widget periodChip(String value, String label) => ChoiceChip(
      label: Text(label),
      selected: _period == value,
      showCheckmark: false,
      onSelected: (_) {
        _period = value;
        _load();
      },
    );

    final body = Column(
      children: [
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              scopeChip('global', l.lbGlobal, const Icon3D('globe', size: 22)),
              const SizedBox(width: 8),
              scopeChip(
                'country',
                session.me?.country == null
                    ? l.lbCountry
                    : countryName(session.me?.country, countryLang(context)),
                FlagIcon(session.me?.country, size: 20),
              ),
              const SizedBox(width: 8),
              scopeChip(
                'countries',
                l.lbCountries,
                const Icon3D('ribbon_star', size: 22),
              ),
              const SizedBox(width: 8),
              if (_period != 'daily')
                scopeChip('friends', l.friends, const Icon3D('team', size: 22)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          children: [
            periodChip(
              'season',
              '${l.lbSeason} ${_data?['season'] ?? ''}'.trim(),
            ),
            periodChip('all', l.lbAllTime),
            periodChip('daily', l.lbToday),
          ],
        ),
        if (me != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Pill(l.yourRank(me['rank'] as int), color: AppColors.amber),
          ),
        Expanded(
          child: _loading && _data == null
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _load,
                  child: entries.isEmpty
                      ? ListView(
                          children: [
                            const SizedBox(height: 40),
                            const Center(child: Icon3D('clock', size: 72)),
                            Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                l.noEntries,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                          ],
                        )
                      : ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            if (entries.length >= 3)
                              _Podium(
                                entries: entries.take(3).toList(),
                                countries: countries,
                              ),
                            for (final e in entries.skip(
                              entries.length >= 3 ? 3 : 0,
                            ))
                              _Row(
                                entry: e,
                                countries: countries,
                                myId: session.me?.id,
                                myCountry: session.me?.country,
                              ),
                          ],
                        ),
                ),
        ),
      ],
    );
    return widget.embedded
        ? body
        : Scaffold(
            appBar: AppBar(title: Text(l.leaderboards)),
            body: body,
          );
  }
}

String _title(BuildContext context, Map<String, dynamic> e, bool countries) =>
    countries
    ? countryName(e['country'] as String?, countryLang(context))
    : (e['user'] as Map)['name'] as String;

String _subtitle(BuildContext context, Map<String, dynamic> e, bool countries) {
  final l = context.l10n;
  if (countries) return l.playersN(e['players'] as int);
  if (e['games'] != null) {
    return l.winsGames(e['wins'] as int, e['games'] as int);
  }
  return '';
}

class _Podium extends StatelessWidget {
  const _Podium({required this.entries, required this.countries});

  final List<Map<String, dynamic>> entries;
  final bool countries;

  @override
  Widget build(BuildContext context) {
    final order = [
      (entries[1], 2, 100.0),
      (entries[0], 1, 135.0),
      (entries[2], 3, 80.0),
    ];
    const medals = ['1st_place_medal', '2nd_place_medal', '3rd_place_medal'];
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (e, rank, h) in order)
            Expanded(
              child: Column(
                children: [
                  if (countries)
                    FlagIcon(e['country'] as String?, size: rank == 1 ? 64 : 50)
                  else
                    AvatarBubble(
                      (e['user'] as Map)['avatar'] as String,
                      size: rank == 1 ? 70 : 56,
                    ),
                  const SizedBox(height: 4),
                  Text(
                    _title(context, e, countries),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    context.l10n.points(e['points'] as int),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: h,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.topCenter,
                    padding: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(
                        alpha: rank == 1 ? 0.35 : 0.22,
                      ),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                    ),
                    child: Icon3D(medals[rank - 1], size: 42),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.entry,
    required this.countries,
    this.myId,
    this.myCountry,
  });

  final Map<String, dynamic> entry;
  final bool countries;
  final int? myId;
  final String? myCountry;

  @override
  Widget build(BuildContext context) {
    final mine = countries
        ? entry['country'] == myCountry
        : (entry['user'] as Map)['id'] == myId;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        glow: mine ? AppColors.amber : null,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 34,
              child: Text(
                '${entry['rank']}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (countries)
              FlagIcon(entry['country'] as String?, size: 36)
            else
              AvatarBubble(
                (entry['user'] as Map)['avatar'] as String,
                size: 40,
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NameWithFlag(
                    _title(context, entry, countries),
                    countries
                        ? null
                        : (entry['user'] as Map)['country'] as String?,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    _subtitle(context, entry, countries),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Text(
              context.l10n.points(entry['points'] as int),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
