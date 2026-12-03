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
import '../widgets/avatars.dart';
import '../widgets/neon.dart';
import '../widgets/states.dart';

/// Settings as a short menu: every line is one thing, the details open in
/// their own page or sheet. Nothing to scroll through.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _flagOf = {'fr': 'FR', 'en': 'GB', 'es': 'ES', 'pt': 'BR'};

  Future<void> _pickLanguage(BuildContext context) {
    final l = context.l10n;
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Consumer<SettingsController>(
          builder: (ctx, s, _) => Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.language, style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                for (final code in <String?>[null, ...supportedGameLanguages])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      glow: s.languageCode == code ? AppColors.amber : null,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      onTap: () {
                        s.update((x) => x.languageCode = code);
                        Navigator.pop(ctx);
                      },
                      child: Row(
                        children: [
                          code == null
                              ? const Icon3D('globe', size: 38)
                              : FlagIcon(_flagOf[code], size: 38),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              code == null
                                  ? l.systemLanguage
                                  : languageNames[code]!,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (s.languageCode == code)
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.amber,
                            ),
                        ],
                      ),
                    ),
                  ),
                Text(l.languageNote, style: Theme.of(ctx).textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showScoring(BuildContext context) {
    final l = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.scoringRules, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              _Rule(l.ruleUnique, Points.unique, AppColors.green),
              _Rule(l.ruleShared, Points.shared, AppColors.amber),
              _Rule(l.ruleContest, Points.unique, AppColors.cyan),
              _Rule(l.ruleInvalid, 0, AppColors.red),
            ],
          ),
        ),
      ),
    );
  }

  void _showAbout(BuildContext context) {
    final l = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.panel,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.about, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 10),
              Text(l.aboutBody),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = context.watch<SettingsController>();
    final code = s.languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l.navSettings)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              _MenuTile(
                leading: const Icon(Icons.manage_accounts_rounded, size: 34),
                title: l.settingsAccount,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const _AccountPage()),
                ),
              ),
              _MenuTile(
                leading: code == null
                    ? const Icon3D('globe', size: 34)
                    : FlagIcon(_flagOf[code], size: 34),
                title: l.language,
                value: code == null ? l.systemLanguage : languageNames[code],
                onTap: () => _pickLanguage(context),
              ),
              GlassCard(
                padding: const EdgeInsets.symmetric(vertical: 2),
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
                      onChanged: (v) =>
                          s.update((x) => x.excludeHardLetters = v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _MenuTile(
                leading: const Icon(Icons.category_rounded, size: 34),
                title: l.myCategories,
                value: '${s.customCategories.length}',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const _CategoriesPage(),
                  ),
                ),
              ),
              _MenuTile(
                leading: const Icon(Icons.stars_rounded, size: 34),
                title: l.scoringRules,
                onTap: () => _showScoring(context),
              ),
              _MenuTile(
                leading: const Icon(Icons.info_rounded, size: 34),
                title: l.about,
                onTap: () => _showAbout(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One line of a menu: icon, title, current value, chevron.
class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.leading,
    required this.title,
    required this.onTap,
    this.value,
  });

  final Widget leading;
  final String title;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: onTap,
        child: Row(
          children: [
            SizedBox(width: 38, child: Center(child: leading)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (value != null)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  value!,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _AccountPage extends StatelessWidget {
  const _AccountPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.settingsAccount)),
      body: const SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Align(
            alignment: Alignment.topCenter,
            child: _AccountSection(),
          ),
        ),
      ),
    );
  }
}

/// The player's own category names (a list: it can grow, so it scrolls).
class _CategoriesPage extends StatelessWidget {
  const _CategoriesPage();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = context.watch<SettingsController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(l.myCategories),
        actions: [
          IconButton(
            tooltip: l.addCategory,
            icon: const Icon(Icons.add_circle_rounded, color: AppColors.cyan),
            onPressed: () => addCategoryDialog(context),
          ),
        ],
      ),
      body: SafeArea(
        child: s.customCategories.isEmpty
            ? EmptyState(
                icon: 'heart',
                title: l.noCustomCategories,
                message: l.myCategoriesNote,
                actionLabel: l.addCategory,
                onAction: () => addCategoryDialog(context),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  for (final name in s.customCategories)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GlassCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.edit_note_rounded,
                            color: AppColors.cyan,
                          ),
                          title: Text(name),
                          subtitle: Text(
                            l.learnedCount(
                              s.learnedCount(
                                context.gameLanguage,
                                'custom:$name',
                              ),
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: l.delete,
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () => s.removeCustomCategory(name),
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                    child: Text(
                      l.myCategoriesNote,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
      ),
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
