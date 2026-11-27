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

class ChallengesTab extends StatelessWidget {
  const ChallengesTab({super.key});

  Future<void> _push(BuildContext context, Widget screen) async {
    if (!await ensureOnline(context) || !context.mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.watch<ProfileController>();
    final solo = p.dailyScore(DateTime.now());
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Row(
          children: [
            const Icon3D('trophy', size: 48),
            const SizedBox(width: 10),
            Text(
              l.challenges,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
        SectionTitle(l.dailyMissions),
        for (final m in p.missions()) _MissionCard(mission: m),
        SectionTitle(l.onlineDaily),
        GlassCard(
          gradient: AppColors.coolGradient,
          onTap: () => _push(context, const OnlineDailyScreen()),
          child: Row(
            children: [
              const Icon3D('globe', size: 64),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.onlineDaily,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l.onlineDailyDesc,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 30),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          onTap: () => _push(
            context,
            const LeaderboardScreen(initialScope: 'countries'),
          ),
          child: Row(
            children: [
              const Icon3D('sports_medal', size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${l.leaderboards} · ${l.lbCountries}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
        SectionTitle(l.soloDaily),
        GlassCard(
          gradient: AppColors.warmGradient,
          onTap: () => launchMode(context, GameMode.daily),
          child: Row(
            children: [
              const Icon3D('spiral_calendar', size: 58),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.modeDaily,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      solo == null ? l.modeDailyDesc : l.dailyDone(solo),
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              Icon(
                solo == null
                    ? Icons.play_circle_fill_rounded
                    : Icons.check_circle_rounded,
                size: 34,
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
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('🎉 ${l.xpGained(xp)}')),
                  );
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
