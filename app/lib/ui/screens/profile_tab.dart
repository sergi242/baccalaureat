import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../online/direct_messages.dart';
import '../../online/online_session.dart';
import '../../online/ui/online_gate.dart';
import '../../online/ui/account_screen.dart';
import '../../online/ui/country_picker.dart';
import '../../state/profile_controller.dart';
import '../helpers.dart';
import '../photo_flow.dart';
import '../theme/app_theme.dart';
import '../widgets/identity_editor.dart';
import '../widgets/avatars.dart';
import '../widgets/neon.dart';
import '../widgets/states.dart';
import 'settings_tab.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  int _pane = 0;

  Future<void> _edit(BuildContext context) async {
    final l = context.l10n;
    final profile = context.read<ProfileController>();
    final controller = TextEditingController(text: profile.pseudo);
    final online = context.read<OnlineSession>();
    var avatar = profile.avatar;
    var country = online.country;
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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IdentityEditor(
                  controller: controller,
                  avatar: avatar,
                  onAvatar: (a) => setSheet(() => avatar = a),
                ),
                const SizedBox(height: 14),
                Text(l.photoTitle, style: Theme.of(ctx).textTheme.titleMedium),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          if (await pickProfilePhoto(
                            ctx,
                            ImageSource.gallery,
                          )) {
                            setSheet(() => avatar = profile.avatar);
                          }
                        },
                        icon: const Icon(Icons.photo_library_rounded),
                        label: Text(l.photoGallery),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          if (await pickProfilePhoto(ctx, ImageSource.camera)) {
                            setSheet(() => avatar = profile.avatar);
                          }
                        },
                        icon: const Icon(Icons.photo_camera_rounded),
                        label: Text(l.photoCamera),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CountryCard(
                  code: country,
                  onChanged: (c) => setSheet(() => country = c),
                ),
                const SizedBox(height: 20),
                NeonButton(
                  label: l.save,
                  onPressed: () {
                    final hadPhoto = profile.avatar.startsWith('photo:');
                    if (hadPhoto && !avatar.startsWith('photo:')) {
                      online.removePhoto(avatar);
                    }
                    if (country != null && country != online.country) {
                      online.setCountry(country!);
                    }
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.watch<ProfileController>();
    final next = ProfileController.xpForLevel(p.level + 1);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final stats = [
      (l.statGames, '${p.gamesPlayed}', Icons.sports_esports_rounded),
      (l.statWins, '${p.wins}', Icons.emoji_events_rounded),
      (l.statWinRate, '${(p.winRate * 100).round()}%', Icons.percent_rounded),
      (l.statPoints, '${p.totalPoints}', Icons.stars_rounded),
      (l.statWords, '${p.validWords}', Icons.spellcheck_rounded),
      (l.statUnique, '${p.uniqueWords}', Icons.diamond_rounded),
    ];
    final panes = <Widget>[
      ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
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
          SectionTitle(l.faceToFace),
          const _Rivals(),
          SectionTitle(l.personalRecords),
          Row(
            children: [
              Expanded(
                child: _Record(
                  'ribbon_star',
                  l.statBest,
                  l.points(p.bestScore),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Record('shield', l.statSurvival, '${p.bestSurvival}'),
              ),
              const SizedBox(width: 10),
              Expanded(child: _Record('trophy', l.statWins, '${p.wins}')),
            ],
          ),
        ],
      ),
      ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Pill(
              '${p.trophies.length}/${Trophy.values.length}',
              color: AppColors.amber,
            ),
          ),
          const SizedBox(height: 8),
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
      ),
      p.history.isEmpty
          ? EmptyState(icon: 'trophy', title: l.history, message: l.noHistory)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              children: [
                for (final g in p.history)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              gradient: g.mode.gradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              g.mode.icon,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  g.mode.title(l),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  DateFormat.yMMMd(locale)
                                      .add_Hm()
                                      .format(g.date),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                l.points(g.score),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              if (g.playerCount > 1)
                                Text(
                                  '#${g.rank}/${g.playerCount}',
                                  style: TextStyle(
                                    color: g.rank == 1
                                        ? AppColors.amber
                                        : AppColors.textMuted,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    ];
    return Column(
      children: [
        TabHeader(
          title: l.navProfile,
          trailing: IconButton(
            tooltip: l.navSettings,
            iconSize: 30,
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
        ),
        if (!context.watch<OnlineSession>().hasAccount)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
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
                          l.tempAccountBanner,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          l.tempAccountHint,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _Header(p: p, next: next, onEdit: () => _edit(context)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: PillTabs(
            labels: [l.stats, l.trophiesTitle, l.history],
            index: _pane,
            onChanged: (i) => setState(() => _pane = i),
          ),
        ),
        Expanded(child: panes[_pane]),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.p, required this.next, required this.onEdit});

  final ProfileController p;
  final int next;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return GlassCard(
      glow: AppColors.violet,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AvatarBubble(p.avatar, size: 72, ring: AppColors.cyan),
              Positioned(
                right: -8,
                bottom: -4,
                child: Pill(l.levelShort(p.level), color: AppColors.amber),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.pseudo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: p.levelProgress,
                    minHeight: 8,
                    backgroundColor: AppColors.outline,
                    valueColor: const AlwaysStoppedAnimation(AppColors.amber),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.xpProgress(p.xp, next),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l.editProfile,
            iconSize: 26,
            icon: const Icon(Icons.edit_rounded),
            onPressed: onEdit,
          ),
        ],
      ),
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

class _Record extends StatelessWidget {
  const _Record(this.icon, this.label, this.value);

  final String icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Icon3D(icon, size: 34),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Head to head against the players met online.
class _Rivals extends StatefulWidget {
  const _Rivals();

  @override
  State<_Rivals> createState() => _RivalsState();
}

class _RivalsState extends State<_Rivals> {
  Future<List<Rival>>? _future;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final session = context.watch<OnlineSession>();
    if (!session.isReady) {
      return GlassCard(
        onTap: () async {
          if (await ensureOnline(context) && mounted) setState(() {});
        },
        child: Row(
          children: [
            const Icon3D('team', size: 44),
            const SizedBox(width: 12),
            Expanded(child: Text(l.faceToFaceEmpty)),
          ],
        ),
      );
    }
    return FutureBuilder<List<Rival>>(
      future: _future ??= session.rivals(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final rivals = snap.data ?? const <Rival>[];
        if (rivals.isEmpty) {
          return GlassCard(
            child: Row(
              children: [
                const Icon3D('team', size: 44),
                const SizedBox(width: 12),
                Expanded(child: Text(l.faceToFaceEmpty)),
              ],
            ),
          );
        }
        return Column(
          children: [
            for (final r in rivals.take(10))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      AvatarBubble(r.user.avatar, size: 44),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            NameWithFlag(
                              r.user.name,
                              r.user.country,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                              ),
                            ),
                            Text(
                              l.headToHeadLine(r.games, r.wins, r.losses),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${r.wins}–${r.losses}',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: r.wins >= r.losses
                              ? AppColors.green
                              : AppColors.red,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
