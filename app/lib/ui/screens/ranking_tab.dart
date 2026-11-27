import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../online/ui/leaderboard_screen.dart';
import '../../online/ui/online_gate.dart';
import '../../state/profile_controller.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/avatars.dart';
import '../widgets/neon.dart';

class RankingTab extends StatelessWidget {
  const RankingTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.watch<ProfileController>();
    final locale = Localizations.localeOf(context).toLanguageTag();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text(l.navRanking, style: Theme.of(context).textTheme.headlineMedium),
        SectionTitle(l.personalRecords),
        Row(
          children: [
            Expanded(
              child: _Record('ribbon_star', l.statBest, l.points(p.bestScore)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _Record('shield', l.statSurvival, '${p.bestSurvival}'),
            ),
            const SizedBox(width: 10),
            Expanded(child: _Record('trophy', l.statWins, '${p.wins}')),
          ],
        ),
        const SizedBox(height: 14),
        GlassCard(
          glow: AppColors.cyan,
          onTap: () async {
            if (!await ensureOnline(context) || !context.mounted) return;
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LeaderboardScreen(),
              ),
            );
          },
          child: Row(
            children: [
              const Icon(Icons.public_rounded, color: AppColors.cyan),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${l.leaderboards} : ${l.lbGlobal} · ${l.lbCountry} · ${l.lbSeason}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
            ],
          ),
        ),
        SectionTitle(l.history),
        if (p.history.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: Text(
                l.noHistory,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        for (final g in p.history)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: g.mode.gradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(g.mode.icon, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          g.mode.title(l),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          DateFormat.yMMMd(locale).add_Hm().format(g.date),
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
                        style: const TextStyle(fontWeight: FontWeight.w900),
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
