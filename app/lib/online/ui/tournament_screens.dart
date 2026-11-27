import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/dictionary.dart';
import '../../l10n/app_localizations.dart';
import '../../models/category.dart';
import '../../state/settings_controller.dart';
import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/avatars.dart';
import '../../ui/widgets/neon.dart';
import '../online_session.dart';
import '../tournament_controller.dart';
import '../tournament_models.dart';
import 'online_gate.dart';

String roundName(AppLocalizations l, int round, int rounds) {
  if (round == rounds) return l.roundFinal;
  if (round == rounds - 1) return l.roundSemi;
  if (round == rounds - 2) return l.roundQuarter;
  return l.roundNumber(round);
}

String statusLabel(AppLocalizations l, String status) => switch (status) {
  'registering' => l.tournamentRegistering,
  'running' => l.tournamentRunning,
  _ => l.tournamentFinished,
};

/// Signs in, loads a tournament by code and opens it.
Future<void> openTournament(
  BuildContext context,
  Future<TournamentState> Function(OnlineSession session) load,
) async {
  if (!await ensureOnline(context) || !context.mounted) return;
  final session = context.read<OnlineSession>();
  try {
    final state = await load(session);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TournamentScreen(initial: state)),
    );
  } catch (e) {
    if (context.mounted) showError(context, e);
  }
}

// ---------------------------------------------------------------- list

class TournamentsScreen extends StatefulWidget {
  const TournamentsScreen({super.key});

  @override
  State<TournamentsScreen> createState() => _TournamentsScreenState();
}

class _TournamentsScreenState extends State<TournamentsScreen> {
  List<TournamentSummary>? _mine;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list = await context.read<OnlineSession>().myTournaments();
      if (mounted) setState(() => _mine = list);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _joinByCode() async {
    final l = context.l10n;
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.joinTournament),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 6,
          textCapitalization: TextCapitalization.characters,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: 8,
          ),
          decoration: InputDecoration(
            hintText: l.roomCodeHint,
            counterText: '',
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(l.join),
          ),
        ],
      ),
    );
    if (code == null || code.trim().length != 6 || !mounted) return;
    await openTournament(context, (s) => s.joinTournament(code));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final mine = _mine;
    return Scaffold(
      appBar: AppBar(title: Text(l.tournaments)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            const Center(child: Icon3D('trophy', size: 84)),
            const SizedBox(height: 10),
            Text(
              l.tournamentRules,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            NeonButton(
              label: l.createTournament,
              icon: Icons.add_rounded,
              gradient: AppColors.warmGradient,
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CreateTournamentScreen(),
                  ),
                );
                _load();
              },
            ),
            const SizedBox(height: 12),
            NeonButton(
              label: l.joinTournament,
              icon: Icons.vpn_key_rounded,
              gradient: AppColors.coolGradient,
              onPressed: _joinByCode,
            ),
            SectionTitle(l.tournaments),
            if (mine == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (mine.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l.noTournaments, textAlign: TextAlign.center),
              ),
            for (final t in mine ?? const <TournamentSummary>[])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  onTap: () async {
                    await openTournament(context, (s) => s.tournament(t.code));
                    _load();
                  },
                  child: Row(
                    children: [
                      Icon3D(
                        t.status == 'finished' ? 'ribbon_star' : 'trophy',
                        size: 44,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${statusLabel(l, t.status)} · ${l.playersCount(t.players, t.maxPlayers)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Pill(t.code, color: Colors.white),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- create

class CreateTournamentScreen extends StatefulWidget {
  const CreateTournamentScreen({super.key});

  @override
  State<CreateTournamentScreen> createState() => _CreateTournamentScreenState();
}

class _CreateTournamentScreenState extends State<CreateTournamentScreen> {
  late final SettingsController _settings = context.read<SettingsController>();
  late final Future<Dictionary> _dictionary = context.loadDictionary();
  final _name = TextEditingController();
  late final Set<String> _selected = {
    ..._settings.selectedCategories.where((c) => !c.startsWith('custom:')),
  };
  int _seconds = 60;
  int _maxPlayers = 8;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create(List<Category> all) async {
    final body = {
      'name': _name.text.trim(),
      'language': context.gameLanguage,
      'category_ids': [
        for (final c in all)
          if (_selected.contains(c.id)) c.id,
      ],
      'round_seconds': _seconds,
      'max_players': _maxPlayers,
    };
    final navigator = Navigator.of(context);
    await openTournament(context, (s) => s.createTournament(body));
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.createTournament)),
      body: FutureBuilder<Dictionary>(
        future: _dictionary,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data!.categories;
          final count = all.where((c) => _selected.contains(c.id)).length;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    TextField(
                      controller: _name,
                      maxLength: 40,
                      decoration: InputDecoration(
                        hintText: l.tournamentName,
                        counterText: '',
                        prefixIcon: const Icon(Icons.emoji_events_rounded),
                      ),
                    ),
                    SectionTitle(
                      l.categories,
                      trailing: Pill(
                        l.categoriesCount(count),
                        color: count >= 3 ? AppColors.cyan : AppColors.red,
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in all)
                          FilterChip(
                            label: Text(c.name),
                            selected: _selected.contains(c.id),
                            onSelected: (v) => setState(
                              () => v
                                  ? _selected.add(c.id)
                                  : _selected.remove(c.id),
                            ),
                          ),
                      ],
                    ),
                    SectionTitle(l.timer),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final v in const [45, 60, 90])
                          ChoiceChip(
                            label: Text(l.seconds(v)),
                            selected: _seconds == v,
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _seconds = v),
                          ),
                      ],
                    ),
                    SectionTitle(l.maxPlayers),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final v in const [4, 8, 12, 16])
                          ChoiceChip(
                            label: Text('$v'),
                            selected: _maxPlayers == v,
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _maxPlayers = v),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    GlassCard(child: Text(l.tournamentRules)),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: NeonButton(
                    label: l.create,
                    icon: Icons.add_rounded,
                    gradient: AppColors.warmGradient,
                    onPressed: count >= 3 ? () => _create(all) : null,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// -------------------------------------------------------------- detail

class TournamentScreen extends StatefulWidget {
  const TournamentScreen({super.key, required this.initial});

  final TournamentState initial;

  @override
  State<TournamentScreen> createState() => _TournamentScreenState();
}

class _TournamentScreenState extends State<TournamentScreen> {
  late final TournamentController c = TournamentController(
    context.read<OnlineSession>(),
    widget.initial,
  );

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    if (c.state.isRegistering) await c.leave();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _playMatch(TournamentMatchView m) async {
    await openRoom(context, (s) => s.joinRoom(m.roomCode!));
    await c.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final t = c.state;
        final me = c.myId;
        final open = t.myOpenMatch(me);
        final out = t.eliminatedRound(me);
        return Scaffold(
          appBar: AppBar(
            title: Text(t.name),
            actions: [
              if (t.isRegistering)
                IconButton(
                  tooltip: l.leaveTournament,
                  icon: const Icon(Icons.logout_rounded),
                  onPressed: _leave,
                ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                GlassCard(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: t.code));
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l.codeCopied)));
                  },
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Text(
                        l.tournamentCode,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      Text(
                        t.code,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.copy_rounded),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    Pill(statusLabel(l, t.status), color: AppColors.amber),
                    Pill(
                      l.playersCount(t.players.length, t.maxPlayers),
                      color: Colors.white,
                    ),
                    Pill(l.seconds(t.roundSeconds), color: AppColors.cyan),
                  ],
                ),
                const SizedBox(height: 14),
                if (t.isFinished) _Champion(t: t, me: me),
                if (open != null)
                  _MatchReadyCard(
                    c: c,
                    match: open,
                    onPlay: () => _playMatch(open),
                  ),
                if (out != null && t.isRunning)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      child: Column(
                        children: [
                          Text(
                            l.youAreEliminated(out),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            l.tournamentMatchLoser,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                if (t.isRegistering) ..._registration(l, t),
                if (!t.isRegistering) ...[
                  SectionTitle(l.bracket),
                  _Bracket(t: t, me: me),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _registration(AppLocalizations l, TournamentState t) {
    final enough = t.players.length >= 3;
    return [
      SectionTitle(l.playersCount(t.players.length, t.maxPlayers)),
      for (final p in t.players)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                AvatarBubble(
                  p.avatar,
                  size: 40,
                  ring: p.id == c.myId ? AppColors.amber : Colors.white,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: NameWithFlag(
                    p.name,
                    p.country,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Pill(l.levelShort(p.level), color: AppColors.amber),
                if (p.id == t.hostId) ...[
                  const SizedBox(width: 6),
                  Pill(l.host, color: AppColors.pink),
                ],
              ],
            ),
          ),
        ),
      const SizedBox(height: 12),
      GlassCard(child: Text(l.tournamentRules)),
      const SizedBox(height: 16),
      if (c.isHost)
        NeonButton(
          label: enough ? l.tournamentStart : l.needThreePlayers,
          icon: Icons.play_arrow_rounded,
          gradient: AppColors.warmGradient,
          onPressed: enough && !c.busy
              ? () async {
                  if (!await c.start() && mounted && c.lastError != null) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l.errGeneric)));
                  }
                }
              : null,
        )
      else
        Center(
          child: Text(
            l.waitingHost,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
        ),
    ];
  }
}

class _Champion extends StatelessWidget {
  const _Champion({required this.t, required this.me});

  final TournamentState t;
  final int me;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final champ = t.player(t.championId);
    if (champ == null) return const SizedBox.shrink();
    final mine = champ.id == me;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        gradient: AppColors.warmGradient,
        child: Row(
          children: [
            const Icon3D('trophy', size: 70),
            const SizedBox(width: 12),
            AvatarBubble(champ.avatar, size: 60, ring: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                mine ? l.youAreChampion : l.championName(champ.name),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MatchReadyCard extends StatelessWidget {
  const _MatchReadyCard({
    required this.c,
    required this.match,
    required this.onPlay,
  });

  final TournamentController c;
  final TournamentMatchView match;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = c.state;
    final other = t.player(
      match.player1Id == c.myId ? match.player2Id : match.player1Id,
    );
    final left = c.joinSecondsLeft;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        gradient: AppColors.greenGradient,
        child: Column(
          children: [
            Text(
              '${roundName(l, match.round, t.rounds)} · ${l.matchReady}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AvatarBubble(
                  c.session.me!.avatar,
                  size: 56,
                  ring: AppColors.amber,
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    'Vs.',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                  ),
                ),
                if (other != null) AvatarBubble(other.avatar, size: 56),
              ],
            ),
            if (other != null)
              Text(
                other.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (left != null) Text(l.matchDeadline(left)),
            const SizedBox(height: 12),
            NeonButton(
              label: l.playMatch,
              icon: Icons.play_arrow_rounded,
              gradient: AppColors.warmGradient,
              onPressed: onPlay,
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- bracket

class _Bracket extends StatelessWidget {
  const _Bracket({required this.t, required this.me});

  final TournamentState t;
  final int me;

  static const _cardHeight = 96.0;
  static const _cardWidth = 176.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final firstRound = t.matchesOfRound(1).length;
    final height = firstRound * (_cardHeight + 12);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var r = 1; r <= t.rounds; r++)
            Padding(
              padding: const EdgeInsets.only(right: 14),
              child: SizedBox(
                width: _cardWidth,
                child: Column(
                  children: [
                    Pill(
                      roundName(l, r, t.rounds),
                      color: r == t.rounds ? AppColors.amber : Colors.white,
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: height,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          for (final m in t.matchesOfRound(r))
                            _MatchCard(t: t, m: m, me: me, height: _cardHeight),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({
    required this.t,
    required this.m,
    required this.me,
    required this.height,
  });

  final TournamentState t;
  final TournamentMatchView m;
  final int me;
  final double height;

  String? _result(AppLocalizations l) => switch (m.result) {
    'bye' => l.resultBye,
    'forfeit' => l.resultForfeit,
    'walkover' => l.resultWalkover,
    'tiebreak' => l.resultTiebreak,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final mine = m.involves(me);
    final result = _result(l);
    return Container(
      height: height,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: mine && !m.isDone
              ? AppColors.amber
              : Colors.white.withValues(alpha: 0.25),
          width: mine && !m.isDone ? 2.5 : 1.5,
        ),
      ),
      child: Column(
        children: [
          _row(l, m.player1Id),
          const SizedBox(height: 4),
          _row(l, m.player2Id),
          const Spacer(),
          if (result != null)
            Text(
              result,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            )
          else if (m.status == 'pending')
            Text(
              l.matchPending,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            )
          else if (m.status == 'ready')
            Text(
              l.tournamentRunning,
              style: const TextStyle(fontSize: 11, color: AppColors.amber),
            ),
        ],
      ),
    );
  }

  Widget _row(AppLocalizations l, int? id) {
    final p = t.player(id);
    final won = m.isDone && m.winnerId == id && id != null;
    final lost = m.isDone && m.winnerId != id && id != null;
    return Opacity(
      opacity: lost ? 0.45 : 1,
      child: Row(
        children: [
          if (p == null)
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.15),
              ),
            )
          else
            AvatarBubble(
              p.avatar,
              size: 26,
              ring: id == me ? AppColors.amber : Colors.white,
            ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              p?.name ?? (m.isBye ? '—' : '?'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: won || id == me ? FontWeight.w700 : FontWeight.w500,
                color: id == me ? AppColors.amber : null,
              ),
            ),
          ),
          if (p?.seed != null && !won)
            Text(
              '#${p!.seed}',
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            ),
          if (won)
            const Icon(
              Icons.check_circle_rounded,
              size: 18,
              color: AppColors.green,
            ),
        ],
      ),
    );
  }
}
