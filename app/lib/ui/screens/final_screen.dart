import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../game/game_controller.dart';
import '../../models/game_mode.dart';
import '../../models/player.dart';
import '../../online/online_session.dart';
import '../../online/ui/account_screen.dart';
import '../../state/profile_controller.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/avatars.dart';
import '../widgets/neon.dart';
import 'game_screen.dart';

class FinalScreen extends StatelessWidget {
  const FinalScreen({
    super.key,
    required this.game,
    required this.summary,
    required this.xpGained,
    required this.newTrophies,
  });

  final GameController game;
  final GameSummary summary;
  final int xpGained;
  final List<Trophy> newTrophies;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ranking = game.ranking;
    final solo = game.players.length == 1;
    final won = summary.won;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                children: [
                  Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.elasticOut,
                      builder: (context, t, child) =>
                          Transform.scale(scale: t, child: child),
                      child: Icon3D(
                        won ? 'trophy' : (solo ? 'ribbon_star' : 'star'),
                        size: 100,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: GradientText(
                      won ? l.victory : l.gameOver,
                      gradient: won
                          ? AppColors.warmGradient
                          : AppColors.primaryGradient,
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      game.config.mode.title(l),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _ScoreRow(
                    score: summary.score,
                    xp: xpGained,
                    rankText: solo
                        ? (game.config.mode == GameMode.survival
                              ? l.survivedRounds(summary.survivedRounds)
                              : null)
                        : l.rankLabel(summary.rank, summary.playerCount),
                  ),
                  if (!solo) ...[
                    const SizedBox(height: 22),
                    _Podium(ranking: ranking.take(3).toList()),
                    const SizedBox(height: 12),
                    for (final (i, p) in ranking.indexed.skip(3))
                      _RankRow(rank: i + 1, player: p),
                  ],
                  if (newTrophies.isNotEmpty) ...[
                    SectionTitle(l.newTrophies),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final t in newTrophies)
                          GlassCard(
                            glow: AppColors.amber,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon3D(t.icon, size: 26),
                                const SizedBox(width: 8),
                                Text(
                                  t.label(l),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: Column(
                children: [
                  // A few games in, a temporary account is invited to save
                  // its progress.
                  if (context.watch<ProfileController>().gamesPlayed >= 3 &&
                      !context.watch<OnlineSession>().hasAccount &&
                      !context.watch<ProfileController>().accountBonusClaimed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        glow: AppColors.amber,
                        padding: const EdgeInsets.all(12),
                        onTap: () => requireAccount(context),
                        child: Row(
                          children: [
                            const Icon3D('heart', size: 40),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l.saveProgressTitle,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    l.saveProgressHint(
                                      ProfileController.accountBonusXp,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                    ),
                  NeonButton(
                    label: l.playAgain,
                    icon: Icons.replay_rounded,
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => GameScreen(
                          config: game.config,
                          dictionary: game.dictionary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.home_rounded),
                    label: Text(l.backHome),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.score, required this.xp, this.rankText});

  final int score;
  final int xp;
  final String? rankText;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return GlassCard(
      glow: AppColors.violet,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TweenAnimationBuilder<int>(
                  tween: IntTween(begin: 0, end: score),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) => Text(
                    l.points(v),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (rankText != null)
                  Text(rankText!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Pill(l.xpGained(xp), color: AppColors.amber),
        ],
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium({required this.ranking});

  final List<Player> ranking;

  @override
  Widget build(BuildContext context) {
    // Display order: 2nd, 1st, 3rd.
    final order = [
      if (ranking.length > 1) (ranking[1], 2, 90.0, const Color(0xFFB0BEC5)),
      (ranking[0], 1, 125.0, AppColors.amber),
      if (ranking.length > 2) (ranking[2], 3, 70.0, const Color(0xFFFF8A65)),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (p, rank, height, color) in order)
          Expanded(
            child: Column(
              children: [
                AvatarBubble(
                  p.avatar,
                  size: rank == 1 ? 60 : 48,
                  ring: p.isHuman ? AppColors.cyan : color,
                ),
                const SizedBox(height: 6),
                Text(
                  p.name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: p.isHuman ? AppColors.cyan : null,
                  ),
                ),
                Text(
                  '${p.total}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: height),
                  duration: Duration(milliseconds: 500 + 200 * rank),
                  curve: Curves.easeOutBack,
                  builder: (context, h, _) => Container(
                    height: h,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.topCenter,
                    padding: const EdgeInsets.only(top: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color, color.withValues(alpha: 0.25)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(14),
                      ),
                    ),
                    child: Text(
                      '$rank',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({required this.rank, required this.player});

  final int rank;
  final Player player;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '$rank',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
            AvatarBubble(player.avatar, size: 32, dimmed: player.eliminated),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                player.name,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: player.isHuman ? AppColors.cyan : null,
                ),
              ),
            ),
            Text(
              '${player.total}',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }
}
