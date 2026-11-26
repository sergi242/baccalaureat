import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/dictionary.dart';
import '../../game/scoring.dart';
import '../../state/settings_controller.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/neon.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = context.watch<SettingsController>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text(l.navSettings, style: Theme.of(context).textTheme.headlineMedium),
        SectionTitle(l.language),
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: RadioGroup<String?>(
            groupValue: s.languageCode,
            onChanged: (v) => s.update((x) => x.languageCode = v),
            child: Column(
              children: [
                RadioListTile<String?>(
                  value: null,
                  title: Text(l.systemLanguage),
                ),
                for (final code in supportedGameLanguages)
                  RadioListTile<String?>(
                    value: code,
                    title: Text(languageNames[code]!),
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text(
            l.languageNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        SectionTitle(l.navSettings),
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.volume_up_rounded),
                title: Text(l.sound),
                value: s.sound,
                onChanged: (v) => s.update((x) => x.sound = v),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.vibration_rounded),
                title: Text(l.vibrations),
                value: s.haptics,
                onChanged: (v) => s.update((x) => x.haptics = v),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.abc_rounded),
                title: Text(l.hardLetters),
                value: s.excludeHardLetters,
                onChanged: (v) => s.update((x) => x.excludeHardLetters = v),
              ),
            ],
          ),
        ),
        SectionTitle(l.scoringRules),
        GlassCard(
          child: Column(
            children: [
              _Rule(l.ruleUnique, Points.unique, AppColors.green),
              _Rule(l.ruleShared, Points.shared, AppColors.amber),
              _Rule(l.ruleContest, Points.unique, AppColors.cyan),
              _Rule(l.ruleInvalid, 0, AppColors.red),
            ],
          ),
        ),
        SectionTitle(l.about),
        GlassCard(child: Text(l.aboutBody)),
      ],
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule(this.text, this.points, this.color);

  final String text;
  final int points;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
          Text(
            context.l10n.points(points),
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
