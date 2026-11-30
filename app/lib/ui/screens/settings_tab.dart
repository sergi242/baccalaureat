import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/dictionary.dart';
import '../../game/scoring.dart';
import '../../online/online_session.dart';
import '../../online/ui/account_screen.dart';
import '../../online/ui/online_gate.dart';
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
        SectionTitle(l.settingsAccount),
        const _AccountSection(),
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

/// The account: e-mail and the sign-in methods linked to it. An account
/// starts with an e-mail or a social login and can get the others later.
class _AccountSection extends StatefulWidget {
  const _AccountSection();

  @override
  State<_AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends State<_AccountSection> {
  Future<List<String>>? _providers;

  Future<void> _link(String provider) async {
    final session = context.read<OnlineSession>();
    final language = context.gameLanguage;
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    try {
      await session.socialLogin(provider, language: language);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.errGeneric)));
    }
    if (mounted) setState(() {});
  }

  Future<void> _addEmail() async {
    final session = context.read<OnlineSession>();
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final email = TextEditingController();
    final password = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.signInEmail),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(hintText: l.emailLabel),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: password,
              obscureText: true,
              decoration: InputDecoration(hintText: l.passwordHint),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await session.emailRegister(email.text.trim(), password.text);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.errGeneric)));
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final session = context.watch<OnlineSession>();
    final me = session.me;
    if (!session.isReady || me == null) {
      return GlassCard(
        onTap: () async {
          if (await ensureOnline(context) && mounted) setState(() {});
        },
        child: Row(
          children: [
            const Icon(Icons.manage_accounts_rounded, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l.accountManage,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      );
    }
    if (!me.hasAccount) {
      return GlassCard(
        glow: AppColors.amber,
        onTap: () => requireAccount(context),
        child: Row(
          children: [
            const Icon(Icons.person_add_alt_1_rounded, size: 30),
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
      );
    }
    _providers ??= session.socialProviders().catchError(
      (Object _) => <String>[],
    );
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.mail_rounded),
            title: Text(me.email ?? l.accountEmailNone),
            trailing: me.email == null
                ? TextButton(
                    onPressed: _addEmail,
                    child: Text(l.accountEmailAdd),
                  )
                : const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.green,
                  ),
          ),
          FutureBuilder<List<String>>(
            future: _providers,
            builder: (context, snap) => Column(
              children: [
                for (final p in const [
                  'google',
                  'apple',
                  'facebook',
                  'discord',
                ])
                  if ((snap.data ?? const <String>[]).contains(p))
                    ListTile(
                      leading: Icon(switch (p) {
                        'apple' => Icons.apple,
                        'discord' => Icons.sports_esports_rounded,
                        'facebook' => Icons.facebook_rounded,
                        _ => Icons.g_mobiledata_rounded,
                      }),
                      title: Text(switch (p) {
                        'google' => 'Google',
                        'apple' => 'Apple',
                        'facebook' => 'Facebook',
                        _ => 'Discord',
                      }),
                      trailing: me.providers.contains(p)
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(l.accountLinked),
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.green,
                                ),
                              ],
                            )
                          : TextButton(
                              onPressed: () => _link(p),
                              child: Text(l.accountLink),
                            ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
