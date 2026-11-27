import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/profile_controller.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/identity_editor.dart';
import '../widgets/avatars.dart';
import '../widgets/neon.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _edit(BuildContext context) async {
    final l = context.l10n;
    final profile = context.read<ProfileController>();
    final controller = TextEditingController(text: profile.pseudo);
    var avatar = profile.avatar;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            24,
            20,
            20 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IdentityEditor(
                controller: controller,
                avatar: avatar,
                onAvatar: (a) => setSheet(() => avatar = a),
              ),
              const SizedBox(height: 24),
              NeonButton(
                label: l.save,
                onPressed: () {
                  if (controller.text.trim().isNotEmpty) {
                    profile.setIdentity(
                      pseudo: controller.text,
                      avatar: avatar,
                    );
                  }
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.watch<ProfileController>();
    final next = ProfileController.xpForLevel(p.level + 1);
    final stats = [
      (l.statGames, '${p.gamesPlayed}', Icons.sports_esports_rounded),
      (l.statWins, '${p.wins}', Icons.emoji_events_rounded),
      (l.statWinRate, '${(p.winRate * 100).round()}%', Icons.percent_rounded),
      (l.statPoints, '${p.totalPoints}', Icons.stars_rounded),
      (l.statWords, '${p.validWords}', Icons.spellcheck_rounded),
      (l.statUnique, '${p.uniqueWords}', Icons.diamond_rounded),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        GlassCard(
          glow: AppColors.violet,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AvatarBubble(p.avatar, size: 96, ring: AppColors.cyan),
                  Positioned(
                    right: -6,
                    bottom: -4,
                    child: Pill(l.levelShort(p.level), color: AppColors.amber),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(p.pseudo, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: p.levelProgress,
                  minHeight: 10,
                  backgroundColor: AppColors.outline,
                  valueColor: const AlwaysStoppedAnimation(AppColors.amber),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l.xpProgress(p.xp, next),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () => _edit(context),
                icon: const Icon(Icons.edit_rounded),
                label: Text(l.editProfile),
              ),
            ],
          ),
        ),
        SectionTitle(l.stats),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.95,
          children: [
            for (final (label, value, icon) in stats)
              GlassCard(
                padding: const EdgeInsets.all(10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: AppColors.cyan),
                    const SizedBox(height: 6),
                    FittedBox(
                      child: Text(
                        value,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
          ],
        ),
        SectionTitle(
          l.trophiesTitle,
          trailing: Pill(
            '${p.trophies.length}/${Trophy.values.length}',
            color: AppColors.amber,
          ),
        ),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.9,
          children: [
            for (final t in Trophy.values)
              _TrophyTile(trophy: t, unlocked: p.trophies.contains(t)),
          ],
        ),
      ],
    );
  }
}

class _TrophyTile extends StatelessWidget {
  const _TrophyTile({required this.trophy, required this.unlocked});

  final Trophy trophy;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      glow: unlocked ? AppColors.amber : null,
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Opacity(
            opacity: unlocked ? 1 : 0.25,
            child: Icon3D(trophy.icon, size: 38),
          ),
          const SizedBox(height: 6),
          Text(
            trophy.label(context.l10n),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: unlocked ? AppColors.text : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
