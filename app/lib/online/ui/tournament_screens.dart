import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/avatars.dart';
import '../../ui/widgets/neon.dart';
import '../online_session.dart';
import '../tournament_controller.dart';
import '../tournament_models.dart';
import '../../ui/widgets/states.dart';
import 'create_tournament_wizard.dart';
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

/// Root of the Tournaments tab: my tournaments, one button to create
/// (guided wizard) and one to join with a code.
class TournamentsTab extends StatelessWidget {
  const TournamentsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        TabHeader(title: l.navTournaments, icon: 'trophy'),
        const Expanded(child: OnlineRequired(child: _TournamentList())),
      ],
    );
  }
}

class _TournamentList extends StatefulWidget {
  const _TournamentList();

  @override
  State<_TournamentList> createState() => _TournamentListState();
}

class _TournamentListState extends State<_TournamentList> {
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
      if (mounted) {
        setState(() => _mine = const []);
        showError(context, e);
      }
    }
  }

  Future<void> _create() async {
    // The wizard covers the whole app; the new tournament opens in this tab.
    final state = await Navigator.of(context, rootNavigator: true)
        .push<TournamentState>(
          MaterialPageRoute(builder: (_) => const CreateTournamentWizard()),
        );
    if (state == null || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TournamentScreen(initial: state)),
    );
    _load();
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
    if (mine == null) return LoadingView(message: l.loading);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: NeonButton(
                  label: l.createTournament,
                  icon: Icons.add_rounded,
                  gradient: AppColors.warmGradient,
                  height: 52,
                  fontSize: 16,
                  onPressed: _create,
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 64,
                child: NeonButton(
                  label: '',
                  icon: Icons.vpn_key_rounded,
                  gradient: AppColors.coolGradient,
                  height: 52,
                  onPressed: _joinByCode,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: mine.isEmpty
              ? EmptyState(
                  icon: 'trophy',
                  title: l.noTournaments,
                  message: l.tournamentRules,
                  actionLabel: l.joinTournament,
                  onAction: _joinByCode,
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: mine.length,
                    itemBuilder: (context, i) {
                      final t = mine[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          onTap: () async {
                            await openTournament(
                              context,
                              (s) => s.tournament(t.code),
                            );
                            _load();
                          },
                          child: Row(
                            children: [
                              Icon3D(
                                t.status == 'finished'
                                    ? 'ribbon_star'
                                    : 'trophy',
                                size: 48,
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
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Pill(t.code, color: Colors.white),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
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
