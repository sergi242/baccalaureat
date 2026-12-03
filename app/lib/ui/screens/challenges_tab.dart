import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/game_mode.dart';
import '../../online/ui/leaderboard_screen.dart';
import '../../online/ui/online_daily_screen.dart';
import '../../online/ui/online_gate.dart';
import '../../state/profile_controller.dart';
import '../game_launcher.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/avatars.dart';
import '../widgets/neon.dart';
import '../widgets/states.dart';

/// Missions on one tab, online and daily challenges on the other: each
/// fits on a screen.
class ChallengesTab extends StatefulWidget {
  const ChallengesTab({super.key});

  @override
  State<ChallengesTab> createState() => _ChallengesTabState();
}

class _ChallengesTabState extends State<ChallengesTab> {
  int _pane = 0;

  Future<void> _push(BuildContext context, Widget screen) async {
    if (!await ensureOnline(context) || !context.mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  Widget _bigCard({
    required Gradient? gradient,
    required String icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    IconData trailing = Icons.chevron_right_rounded,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: GlassCard(
      gradient: gradient,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          Icon3D(icon, size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Icon(trailing, size: 30),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.watch<ProfileController>();
    final solo = p.dailyScore(DateTime.now());
    return Column(
      children: [
        TabHeader(title: l.challenges, icon: 'trophy'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: PillTabs(
            labels: [l.tabMissions, l.tabOnlineChallenges],
            index: _pane,
            onChanged: (i) => setState(() => _pane = i),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 48),
            children: _pane == 0
                ? [for (final m in p.missions()) _MissionCard(mission: m)]
                : [
                    _bigCard(
                      gradient: AppColors.warmGradient,
                      icon: 'calendar',
                      title: l.modeDaily,
                      subtitle: solo == null
                          ? l.modeDailyDesc
                          : l.dailyDone(solo),
                      trailing: solo == null
                          ? Icons.play_circle_fill_rounded
                          : Icons.check_circle_rounded,
                      onTap: () => launchMode(context, GameMode.daily),
                    ),
                    _bigCard(
                      gradient: AppColors.coolGradient,
                      icon: 'globe',
                      title: l.onlineDaily,
                      subtitle: l.onlineDailyDesc,
                      onTap: () => _push(context, const OnlineDailyScreen()),
                    ),
                    _bigCard(
                      gradient: null,
                      icon: 'ribbon_star',
                      title: '${l.leaderboards} · ${l.lbCountries}',
                      subtitle: l.lbCountry,
                      onTap: () => _push(
                        context,
                        const LeaderboardScreen(initialScope: 'countries'),
                      ),
                    ),
                  ],
          ),
        ),
      ],
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({required this.mission});

  final Mission mission;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.watch<ProfileController>();
    final progress = p.missionProgress(mission.kind).clamp(0, mission.target);
    final done = p.missionDone(mission);
    final claimed = p.missionClaimed(mission.kind);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        glow: done && !claimed ? AppColors.amber : null,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon3D(mission.icon, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mission.label(l),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress / mission.target,
                      minHeight: 10,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      valueColor: AlwaysStoppedAnimation(
                        done ? AppColors.green : AppColors.amber,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$progress / ${mission.target}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (claimed)
              Column(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.green,
                    size: 30,
                  ),
                  Text(l.claimed, style: const TextStyle(fontSize: 12)),
                ],
              )
            else if (done)
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.amber),
                onPressed: () {
                  final xp = p.claimMission(mission);
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(l.xpGained(xp))));
                },
                child: Text(l.claim),
              )
            else
              Pill(l.xpGained(mission.xp), color: AppColors.amber),
          ],
        ),
      ),
    );
  }
}
