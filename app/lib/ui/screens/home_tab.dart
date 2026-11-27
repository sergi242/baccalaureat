import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/game_mode.dart';
import '../../state/profile_controller.dart';
import '../../online/ui/create_room_screen.dart';
import '../../online/ui/friends_screen.dart';
import '../../online/ui/leaderboard_screen.dart';
import '../../online/ui/online_gate.dart';
import '../game_launcher.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/neon.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        const _ProfileHeader(),
        const SizedBox(height: 20),
        _HeroPlay(
          onTap: () => launchMode(context, GameMode.classic, quick: true),
        ),
        const SizedBox(height: 14),
        const _DailyCard(),
        SectionTitle(l.gameModes),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.05,
          children: [
            for (final mode in const [
              GameMode.classic,
              GameMode.duel,
              GameMode.battleRoyale,
              GameMode.survival,
            ])
              _ModeTile(mode: mode),
          ],
        ),
        SectionTitle(l.onlineSection),
        _OnlineTile(
          Icons.public_rounded,
          l.playStrangers,
          onTap: () =>
              openRoom(context, (s) => s.matchmake(context.gameLanguage)),
          highlight: true,
        ),
        _OnlineTile(
          Icons.add_circle_outline_rounded,
          l.createRoom,
          onTap: () => _push(context, const CreateRoomScreen()),
        ),
        _OnlineTile(
          Icons.vpn_key_rounded,
          l.joinRoom,
          onTap: () => joinWithCodeDialog(context),
        ),
        _OnlineTile(
          Icons.groups_rounded,
          l.teamMode,
          onTap: () => _push(context, const CreateRoomScreen(teams: true)),
        ),
        _OnlineTile(
          Icons.people_alt_rounded,
          l.friends,
          onTap: () => _push(context, const FriendsScreen()),
        ),
        _OnlineTile(
          Icons.leaderboard_rounded,
          l.leaderboards,
          onTap: () => _push(context, const LeaderboardScreen()),
        ),
        _OnlineTile(Icons.emoji_events_rounded, l.tournament),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.watch<ProfileController>();
    final next = ProfileController.xpForLevel(p.level + 1);
    return Row(
      children: [
        AvatarBubble(p.avatar, size: 56, ring: AppColors.cyan),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.hello(p.pseudo),
                style: Theme.of(context).textTheme.titleLarge,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Pill(l.levelShort(p.level), color: AppColors.amber),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: p.levelProgress,
                        minHeight: 8,
                        backgroundColor: AppColors.outline,
                        valueColor: const AlwaysStoppedAnimation(
                          AppColors.amber,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l.xpProgress(p.xp, next),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroPlay extends StatelessWidget {
  const _HeroPlay({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.pink.withValues(alpha: 0.45),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            children: [
              Positioned(
                right: -10,
                top: -18,
                child: Text(
                  'A',
                  style: TextStyle(
                    fontSize: 170,
                    fontWeight: FontWeight.w900,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l.quickPlay.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l.quickPlaySub,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: AppColors.pink,
                        size: 44,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyCard extends StatelessWidget {
  const _DailyCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final score = context.watch<ProfileController>().dailyScore(DateTime.now());
    return GlassCard(
      glow: AppColors.amber,
      onTap: () => launchMode(context, GameMode.daily),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: AppColors.warmGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.today_rounded, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.modeDaily,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  score == null ? l.modeDailyDesc : l.dailyDone(score),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Icon(
            score == null
                ? Icons.chevron_right_rounded
                : Icons.check_circle_rounded,
            color: score == null ? AppColors.textMuted : AppColors.green,
          ),
        ],
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({required this.mode});

  final GameMode mode;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return GlassCard(
      padding: const EdgeInsets.all(14),
      onTap: () => launchMode(context, mode),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: mode.gradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(mode.icon, color: Colors.white),
          ),
          const Spacer(),
          Text(mode.title(l), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            mode.description(l),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Signs in first, then opens an online screen.
Future<void> _push(BuildContext context, Widget screen) async {
  if (!await ensureOnline(context) || !context.mounted) return;
  await Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => screen));
}

class _OnlineTile extends StatelessWidget {
  const _OnlineTile(
    this.icon,
    this.label, {
    this.onTap,
    this.highlight = false,
  });

  final IconData icon;
  final String label;

  /// Null: not available yet ("soon").
  final VoidCallback? onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        glow: highlight ? AppColors.cyan : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap:
            onTap ??
            () => showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                icon: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.amber,
                ),
                title: Text(label),
                content: Text(l.comingSoon),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(l.ok),
                  ),
                ],
              ),
            ),
        child: Row(
          children: [
            Icon(
              icon,
              color: onTap == null ? AppColors.textMuted : AppColors.cyan,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            if (onTap == null)
              Pill(l.comingSoon, color: AppColors.textMuted)
            else
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
          ],
        ),
      ),
    );
  }
}
