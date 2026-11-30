import 'package:material_ui/material_ui.dart';

import '../../game/game_controller.dart';
import '../../l10n/app_localizations.dart';
import '../../models/game_mode.dart';
import '../../models/player.dart';
import '../../models/round_result.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/neon.dart';
import 'game_screen.dart';

extension AnswerStatusUi on AnswerStatus {
  Color get color => switch (this) {
    AnswerStatus.unique => AppColors.green,
    AnswerStatus.shared => AppColors.amber,
    AnswerStatus.unknown => AppColors.cyan,
    AnswerStatus.empty => AppColors.textMuted,
    AnswerStatus.wrongLetter => AppColors.red,
  };

  String label(AppLocalizations l) => switch (this) {
    AnswerStatus.unique => l.statusUnique,
    AnswerStatus.shared => l.statusShared,
    AnswerStatus.unknown => l.statusUnknown,
    AnswerStatus.empty => l.statusEmpty,
    AnswerStatus.wrongLetter => l.statusWrongLetter,
  };
}

class RoundResultsView extends StatelessWidget {
  const RoundResultsView({
    super.key,
    required this.game,
    required this.roundLabel,
    required this.onContinue,
    required this.onQuit,
  });

  final GameController game;
  final String roundLabel;
  final VoidCallback onContinue;
  final VoidCallback onQuit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final round = game.lastRound!;
    final roundPlayers =
        game.players.where((p) => round.answers.containsKey(p.id)).toList()
          ..sort(
            (a, b) => round.pointsOf(b.id).compareTo(round.pointsOf(a.id)),
          );
    final banner = _banner(l);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: onQuit,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      roundLabel.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        letterSpacing: 1.4,
                      ),
                    ),
                    Text(
                      l.roundResults,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  round.letter,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              if (banner != null) ...[banner, const SizedBox(height: 12)],
              if (roundPlayers.length > 1)
                _Scoreboard(game: game, players: roundPlayers),
              const SizedBox(height: 12),
              for (final cat in game.config.categoryIds)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _CategoryResult(
                    game: game,
                    categoryId: cat,
                    players: roundPlayers,
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: NeonButton(
              label:
                  game.isFinalRound ||
                      (game.pendingElimination?.isHuman ?? false)
                  ? l.seeResults
                  : l.nextRound,
              icon: Icons.arrow_forward_rounded,
              onPressed: onContinue,
            ),
          ),
        ),
      ],
    );
  }

  Widget? _banner(AppLocalizations l) {
    String? text;
    var color = AppColors.cyan;
    switch (game.config.mode) {
      case GameMode.survival:
        final ok = game.survivedLastRound;
        text = ok ? l.survivalOk : l.survivalFailed;
        color = ok ? AppColors.green : AppColors.red;
      case GameMode.battleRoyale:
        final out = game.pendingElimination;
        if (out != null) {
          text = out.isHuman
              ? l.youWillBeEliminated
              : l.willBeEliminated(out.name);
          color = out.isHuman ? AppColors.red : AppColors.amber;
        }
      default:
        break;
    }
    if (text == null) return null;
    return GlassCard(
      glow: color,
      child: Row(
        children: [
          Icon(
            color == AppColors.green
                ? Icons.verified_rounded
                : Icons.warning_amber_rounded,
            color: color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontWeight: FontWeight.w800, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _Scoreboard extends StatelessWidget {
  const _Scoreboard({required this.game, required this.players});

  final GameController game;
  final List<Player> players;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final round = game.lastRound!;
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 28),
              const Expanded(child: SizedBox()),
              SizedBox(
                width: 64,
                child: Text(
                  l.roundRanking,
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              SizedBox(
                width: 64,
                child: Text(
                  l.overall,
                  textAlign: TextAlign.end,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          for (final (i, p) in players.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: i == 0 ? AppColors.amber : AppColors.textMuted,
                      ),
                    ),
                  ),
                  AvatarBubble(
                    p.avatar,
                    size: 32,
                    ring: p.isHuman ? AppColors.cyan : AppColors.outline,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            p.name,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: p.isHuman ? AppColors.cyan : null,
                            ),
                          ),
                        ),
                        if (round.stopperId == p.id) ...[
                          const SizedBox(width: 6),
                          const Icon(
                            Icons.front_hand_rounded,
                            size: 16,
                            color: AppColors.red,
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 64,
                    child: Text(
                      '+${round.pointsOf(p.id)}',
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        color: AppColors.green,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 64,
                    child: Text(
                      '${p.total}',
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryResult extends StatelessWidget {
  const _CategoryResult({
    required this.game,
    required this.categoryId,
    required this.players,
  });

  final GameController game;
  final String categoryId;
  final List<Player> players;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final round = game.lastRound!;
    final mine = round.results[Player.humanId]![categoryId]!;
    final others = players.where((p) => !p.isHuman).toList();
    return GlassCard(
      padding: const EdgeInsets.all(14),
      glow: mine.status.color.withValues(alpha: 0.6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  categoryName(game.dictionary, categoryId),
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Pill(mine.status.label(l), color: mine.status.color),
              const SizedBox(width: 8),
              Text(
                '+${mine.points}',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: mine.points > 0
                      ? AppColors.green
                      : AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            mine.raw.isEmpty ? '—' : mine.raw,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              decoration: mine.status == AnswerStatus.wrongLetter
                  ? TextDecoration.lineThrough
                  : null,
            ),
          ),
          if (mine.corrected != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                l.correctedTo(mine.corrected!),
                style: const TextStyle(color: AppColors.amber, fontSize: 13),
              ),
            ),
          if (round.votes[categoryId] case final vote?)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Icon(
                    vote.open
                        ? Icons.how_to_vote_rounded
                        : vote.state == 'accepted'
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    size: 20,
                    color: vote.open
                        ? AppColors.cyan
                        : vote.state == 'accepted'
                        ? AppColors.green
                        : AppColors.red,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${vote.open
                          ? l.contestVoting
                          : vote.state == 'accepted'
                          ? l.contestAccepted
                          : l.contestRejected}'
                      ' · ${l.voteTally(vote.yes, vote.no)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: vote.open
                            ? AppColors.cyan
                            : vote.state == 'accepted'
                            ? AppColors.green
                            : AppColors.red,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (mine.status == AnswerStatus.unknown &&
              !round.votes.containsKey(categoryId))
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.cyan,
                    side: const BorderSide(color: AppColors.cyan),
                  ),
                  icon: const Icon(Icons.gavel_rounded, size: 18),
                  label: Text(l.contest),
                  onPressed: () => game.contest(categoryId),
                ),
              ),
            ),
          if (others.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final p in others)
                  _OtherAnswer(
                    player: p,
                    result: round.results[p.id]![categoryId]!,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _OtherAnswer extends StatelessWidget {
  const _OtherAnswer({required this.player, required this.result});

  final Player player;
  final AnswerResult result;

  @override
  Widget build(BuildContext context) {
    final color = result.status.color;
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 3, 10, 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AvatarBubble(player.avatar, size: 22),
          const SizedBox(width: 6),
          Text(
            result.raw.isEmpty ? '—' : result.raw,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: result.raw.isEmpty ? AppColors.textMuted : null,
            ),
          ),
          if (result.points > 0) ...[
            const SizedBox(width: 6),
            Text(
              '+${result.points}',
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
