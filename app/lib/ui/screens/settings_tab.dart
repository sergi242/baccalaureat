import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/dictionary.dart';
import '../../game/scoring.dart';
import '../../online/online_session.dart';
import '../../state/settings_controller.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/neon.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = context.watch<SettingsController>();
    return Scaffold(
      appBar: AppBar(title: Text(l.navSettings)),
      body: SafeArea(child: _body(context, s)),
    );
  }

  Widget _body(BuildContext context, SettingsController s) {
    final l = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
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
        SectionTitle(
          l.myCategories,
          trailing: IconButton(
            tooltip: l.addCategory,
            icon: const Icon(Icons.add_circle_rounded, color: AppColors.cyan),
            onPressed: () => addCategoryDialog(context),
          ),
        ),
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            children: [
              if (s.customCategories.isEmpty)
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: Text(l.noCustomCategories),
                  onTap: () => addCategoryDialog(context),
                ),
              for (final name in s.customCategories)
                ListTile(
                  leading: const Icon(
                    Icons.edit_note_rounded,
                    color: AppColors.cyan,
                  ),
                  title: Text(name),
                  subtitle: Text(
                    l.learnedCount(
                      s.learnedCount(context.gameLanguage, 'custom:$name'),
                    ),
                  ),
                  trailing: IconButton(
                    tooltip: l.delete,
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => s.removeCustomCategory(name),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text(
            l.myCategoriesNote,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        SectionTitle(l.serverUrl),
        const _ServerField(),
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

/// Asks for a category name and saves it in the settings.
Future<String?> addCategoryDialog(BuildContext context) async {
  final l = context.l10n;
  final controller = TextEditingController();
  final name = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.addCategory),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: controller,
            autofocus: true,
            maxLength: 28,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l.customCategoryHint),
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
          Text(l.customCategoryNote, style: Theme.of(ctx).textTheme.bodySmall),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, controller.text),
          child: Text(l.add),
        ),
      ],
    ),
  );
  final trimmed = name?.trim() ?? '';
  if (trimmed.isEmpty || !context.mounted) return null;
  context.read<SettingsController>().addCustomCategory(trimmed);
  return trimmed;
}

class _ServerField extends StatefulWidget {
  const _ServerField();

  @override
  State<_ServerField> createState() => _ServerFieldState();
}

class _ServerFieldState extends State<_ServerField> {
  late final _controller = TextEditingController(
    text: context.read<SettingsController>().serverUrl,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final settings = context.read<SettingsController>();
    final url = _controller.text.trim();
    if (url == settings.serverUrl) return;
    settings.update((s) => s.serverUrl = url);
    // A new server means a new account there.
    context.read<OnlineSession>().reset(forgetAccount: true);
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      keyboardType: TextInputType.url,
      autocorrect: false,
      decoration: InputDecoration(
        hintText: defaultServerUrl,
        prefixIcon: const Icon(Icons.dns_rounded),
      ),
      onSubmitted: (_) => _save(),
      onTapOutside: (_) {
        FocusManager.instance.primaryFocus?.unfocus();
        _save();
      },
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
