import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/game_mode.dart';
import '../../nearby/ui/duel_room_screen.dart';
import '../../online/online_session.dart';
import '../../online/ui/create_room_screen.dart';
import '../../online/ui/account_screen.dart';
import '../../online/ui/friends_screen.dart';
import '../../online/ui/messages_screen.dart';
import '../../online/ui/online_gate.dart';
import '../../state/profile_controller.dart';
import '../game_launcher.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/avatars.dart';
import '../widgets/neon.dart';

/// The Play tab: everything fits on one screen, nothing to scroll.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const modes = [
      GameMode.classic,
      GameMode.duel,
      GameMode.battleRoyale,
      GameMode.survival,
    ];
    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
            child: Column(
              children: [
                const _ProfileHeader(),
                const SizedBox(height: 12),
                _HeroPlay(
                  onTap: () =>
                      launchMode(context, GameMode.classic, quick: true),
                ),
                const SizedBox(height: 10),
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
                    const SizedBox(width: 10),
                    Expanded(
                      child: _BigTile(
                        icon: 'globe',
                        title: l.modeOnline,
                        subtitle: l.playStrangers,
                        gradient: AppColors.coolGradient,
                        onTap: () => openRoom(
                          context,
                          (s) => s.matchmake(context.gameLanguage),
                        ),
                      ),
                    ),
                  ],
                ),
                SectionTitle(l.gameModes),
                Expanded(
                  child: Column(
                    children: [
                      for (var r = 0; r < 2; r++) ...[
                        if (r > 0) const SizedBox(height: 10),
                        Expanded(
                          child: Row(
                            children: [
                              for (var c = 0; c < 2; c++) ...[
                                if (c > 0) const SizedBox(width: 10),
                                Expanded(
                                  child: _ModeTile(mode: modes[r * 2 + c]),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const _FriendsRow(),
              ],
            ),
          ),
        ),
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
    final unread = context.watch<OnlineSession>().unreadMessages;
    return Row(
      children: [
        AvatarBubble(p.avatar, size: 52, ring: Colors.white),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.hello(p.pseudo),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Pill(l.levelShort(p.level), color: AppColors.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 10,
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
            ],
          ),
        ),
        _TopIcon(
          icon: Icons.chat_bubble_rounded,
          tooltip: l.messages,
          badge: unread,
          onTap: () => _push(context, const MessagesScreen(), account: true),
        ),
        _TopIcon(
          icon: Icons.people_alt_rounded,
          tooltip: l.friendsMenu,
          onTap: () => _push(context, const FriendsScreen(), account: true),
        ),
      ],
    );
  }
}

class _TopIcon extends StatelessWidget {
  const _TopIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.2),
            ),
            child: Badge(
              isLabelVisible: badge > 0,
              label: Text('$badge'),
              backgroundColor: AppColors.red,
              child: Icon(icon, size: 26, color: Colors.white),
            ),
          ),
        ),
      ),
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
      padding: const EdgeInsets.fromLTRB(18, 10, 8, 10),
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
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    shadows: [
                      Shadow(color: Color(0x44000000), offset: Offset(0, 3)),
                    ],
                  ),
                ),
                Text(
                  l.quickPlaySub,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(
            width: 82,
            height: 74,
            child: FittedBox(child: _LetterStack()),
          ),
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
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: SizedBox(
        height: 92,
        child: Row(
          children: [
            Icon3D(icon, size: 40),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      height: 1.1,
                    ),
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

class _ModeTile extends StatelessWidget {
  const _ModeTile({required this.mode});

  final GameMode mode;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return GlassCard(
      gradient: mode.gradient,
      padding: const EdgeInsets.all(12),
      onTap: () => launchMode(context, mode),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon3D(mode.icon3d, size: 40),
          const Spacer(),
          Text(
            mode.title(l),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          Text(
            mode.description(l),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Signs in first, then opens an online screen.
Future<void> _push(
  BuildContext context,
  Widget screen, {
  bool root = false,
  bool account = false,
}) async {
  // Messages and friends need a real account, not just a nickname.
  final ok = account
      ? await requireAccount(context)
      : await ensureOnline(context);
  if (!ok || !context.mounted) return;
  await Navigator.of(
    context,
    rootNavigator: root,
  ).push(MaterialPageRoute<void>(builder: (_) => screen));
}

/// Private game, join by code, teams: three compact buttons.
class _FriendsRow extends StatelessWidget {
  const _FriendsRow();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = <(String, String, VoidCallback)>[
      (
        'team',
        l.createRoom,
        () => _push(context, const CreateRoomScreen(), root: true),
      ),
      ('code_entry', l.joinRoom, () => joinWithCodeDialog(context)),
      (
        'team',
        l.teamMode,
        () => _push(context, const CreateRoomScreen(teams: true), root: true),
      ),
    ];
    return Row(
      children: [
        for (final (i, (icon, label, onTap)) in items.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
              onTap: onTap,
              child: SizedBox(
                height: 62,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon3D(icon, size: 30),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        height: 1.05,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Three tilted letter tiles, the game's emblem.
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
