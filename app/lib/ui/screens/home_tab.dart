import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/game_mode.dart';
import '../../nearby/ui/duel_room_screen.dart';
import '../../online/ui/create_room_screen.dart';
import '../../online/ui/friends_screen.dart';
import '../../online/ui/leaderboard_screen.dart';
import '../../online/ui/online_gate.dart';
import '../../online/ui/tournament_screens.dart';
import '../../state/profile_controller.dart';
import '../game_launcher.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/avatars.dart';
import '../widgets/neon.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key, this.onOpenChallenges});

  /// Switches the bottom bar to the challenges tab.
  final VoidCallback? onOpenChallenges;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const _ProfileHeader(),
        const SizedBox(height: 18),
        _HeroPlay(
          onTap: () => launchMode(context, GameMode.classic, quick: true),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _BigTile(
                icon: 'phone',
                title: l.duelRoom,
                subtitle: l.modeNearbyDesc,
                gradient: AppColors.greenGradient,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const DuelRoomScreen(),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BigTile(
                icon: 'globe',
                title: l.modeOnline,
                subtitle: l.playStrangers,
                gradient: AppColors.coolGradient,
                onTap: () =>
                    openRoom(context, (s) => s.matchmake(context.gameLanguage)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _ChallengesCard(onTap: onOpenChallenges),
        SectionTitle(l.gameModes),
        SizedBox(
          height: 168,
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              for (final mode in const [
                GameMode.classic,
                GameMode.duel,
                GameMode.battleRoyale,
                GameMode.survival,
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: SizedBox(width: 150, child: _ModeTile(mode: mode)),
                ),
            ],
          ),
        ),
        SectionTitle(l.friends),
        _FriendsGrid(),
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
        AvatarBubble(p.avatar, size: 64, ring: Colors.white),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.hello(p.pseudo),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Pill(l.levelShort(p.level), color: AppColors.amber),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: p.levelProgress.clamp(0.04, 1),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: AppColors.warmGradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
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
    return GlassCard(
      gradient: AppColors.primaryGradient,
      padding: const EdgeInsets.fromLTRB(20, 18, 14, 18),
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.quickPlay.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    shadows: [
                      Shadow(color: Color(0x44000000), offset: Offset(0, 3)),
                    ],
                  ),
                ),
                Text(
                  l.quickPlaySub,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_arrow_rounded, color: Color(0xFFFF6FB5)),
                      SizedBox(width: 4),
                      Text(
                        'GO !',
                        style: TextStyle(
                          color: Color(0xFFFF6FB5),
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const _LetterStack(),
        ],
      ),
    );
  }
}

class _BigTile extends StatelessWidget {
  const _BigTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
  });

  final String icon;
  final String title;
  final String subtitle;
  final Gradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      gradient: gradient,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: SizedBox(
        height: 150,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon3D(icon, size: 62),
            const Spacer(),
            Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w500, height: 1.15),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChallengesCard extends StatelessWidget {
  const _ChallengesCard({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.watch<ProfileController>();
    final missions = p.missions();
    final done = missions.where(p.missionDone).length;
    final toClaim = p.missionsToClaim;
    return GlassCard(
      gradient: AppColors.warmGradient,
      onTap: onTap,
      child: Row(
        children: [
          const Icon3D('trophy', size: 60),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.challenges,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l.dailyMissions,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (var i = 0; i < missions.length; i++)
                      Container(
                        width: 26,
                        height: 10,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: i < done
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    Text(
                      '$done/${missions.length}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (toClaim > 0)
            Badge(
              label: Text('$toClaim'),
              backgroundColor: AppColors.red,
              child: const Icon3D('gift', size: 46),
            )
          else
            const Icon(Icons.chevron_right_rounded, size: 32),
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
      gradient: mode.gradient,
      padding: const EdgeInsets.all(14),
      onTap: () => launchMode(context, mode),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon3D(mode.icon3d, size: 52),
          const Spacer(),
          Text(
            mode.title(l),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          ),
          Text(
            mode.description(l),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.15,
            ),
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

class _FriendsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = <(String, String, VoidCallback?)>[
      ('team', l.createRoom, () => _push(context, const CreateRoomScreen())),
      ('code_entry', l.joinRoom, () => joinWithCodeDialog(context)),
      (
        'team',
        l.teamMode,
        () => _push(context, const CreateRoomScreen(teams: true)),
      ),
      ('heart', l.friends, () => _push(context, const FriendsScreen())),
      (
        'chart',
        l.leaderboards,
        () => _push(context, const LeaderboardScreen()),
      ),
      (
        'ribbon',
        l.tournaments,
        () => _push(context, const TournamentsScreen()),
      ),
    ];
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 0.9,
      children: [
        for (final (icon, label, onTap) in items)
          GlassCard(
            padding: const EdgeInsets.all(8),
            onTap:
                onTap ??
                () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$label : ${l.comingSoon}')),
                ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Opacity(
                  opacity: onTap == null ? 0.5 : 1,
                  child: Icon3D(icon, size: 46),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.1,
                  ),
                ),
                if (onTap == null)
                  Pill(l.comingSoon, color: AppColors.textMuted),
              ],
            ),
          ),
      ],
    );
  }
}

/// Three tilted letter tiles, the game's emblem.
class _LetterStack extends StatelessWidget {
  const _LetterStack();

  @override
  Widget build(BuildContext context) {
    const tiles = [
      ('A', Color(0xFF5CE1FF), -0.22, Offset(0, 28)),
      ('B', Color(0xFFFFD23F), 0.08, Offset(34, 0)),
      ('C', Color(0xFF7CF08A), 0.28, Offset(64, 34)),
    ];
    return SizedBox(
      width: 116,
      height: 104,
      child: Stack(
        children: [
          for (final (letter, color, angle, offset) in tiles)
            Positioned(
              left: offset.dx,
              top: offset.dy,
              child: Transform.rotate(
                angle: angle,
                child: Container(
                  width: 52,
                  height: 58,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border(bottom: BorderSide(color: color, width: 6)),
                    boxShadow: const [
                      BoxShadow(color: Color(0x33000000), offset: Offset(0, 4)),
                    ],
                  ),
                  child: Text(
                    letter,
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: Color.lerp(color, Colors.black, 0.35),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
