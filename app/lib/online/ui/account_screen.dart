import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/profile_controller.dart';
import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/neon.dart';
import '../../ui/widgets/states.dart';
import '../api.dart';
import '../online_session.dart';
import 'online_gate.dart';

/// Makes sure the player has a real account (not just a nickname), asking
/// them to create one when needed. Returns true when they have one.
Future<bool> requireAccount(BuildContext context) async {
  if (!await ensureOnline(context) || !context.mounted) return false;
  if (context.read<OnlineSession>().hasAccount) return true;
  final ok = await Navigator.of(
    context,
    rootNavigator: true,
  ).push<bool>(MaterialPageRoute<bool>(builder: (_) => const AccountScreen()));
  return ok == true;
}

/// Create an account or sign in: Google, Facebook, Apple, Discord or
/// e-mail. An account made here is not tied to a social login: e-mail comes
/// first and Facebook, Google... can be linked later from the settings.
/// When a temporary account exists, signing in just links to it.
///
/// [onboarding]: the player has no profile yet (first launch).
/// [startInLogin]: open on "I already have an account".
class AccountScreen extends StatefulWidget {
  const AccountScreen({
    super.key,
    this.onboarding = false,
    this.startInLogin = false,
  });

  final bool onboarding;
  final bool startInLogin;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late final OnlineSession session = context.read<OnlineSession>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  Future<List<String>>? _providers;
  bool _busy = false;
  bool _emailOpen = false;
  late bool _login = widget.startInLogin;
  late final bool _emailOpenInit = widget.startInLogin;

  @override
  void initState() {
    super.initState();
    _emailOpen = _emailOpenInit;
    _providers = session.socialProviders().catchError((Object _) => <String>[]);
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final profile = context.read<ProfileController>();
    setState(() => _busy = true);
    try {
      await action();
      final bonus = profile.claimAccountBonus();
      if (bonus > 0) {
        messenger.showSnackBar(SnackBar(content: Text(l.accountBonus(bonus))));
      }
      if (mounted) Navigator.of(context).pop(true);
    } on PlatformException catch (e) {
      final cancelled = e.code.toUpperCase().contains('CANCEL');
      messenger.showSnackBar(
        SnackBar(content: Text(cancelled ? l.signInCancelled : l.errGeneric)),
      );
    } on ApiException catch (e) {
      final text = switch (e.code) {
        'invalid_credentials' => l.invalidCredentials,
        'failed' || 'state_expired' => l.errGeneric,
        _ => onlineErrorText(l, e),
      };
      messenger.showSnackBar(SnackBar(content: Text(text)));
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.errGeneric)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _social(String provider) => _run(
    () => session.socialLogin(
      provider,
      language: context.gameLanguage,
      onboarding: widget.onboarding,
    ),
  );

  void _submitEmail() {
    final email = _email.text.trim();
    final password = _password.text;
    if (!email.contains('@') || password.length < 8) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.passwordHint)));
      return;
    }
    final language = context.gameLanguage;
    // Signed in already (a temporary or a social account): just add the
    // e-mail to it. Otherwise this creates the account.
    final hasSession = session.api?.token != null && session.me != null;
    _run(
      () => _login
          ? session.emailLogin(email, password, language: language)
          : hasSession
          ? session.emailRegister(email, password)
          : session.emailSignup(
              email,
              password,
              language: language,
              onboarding: widget.onboarding,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.startInLogin ? l.haveAccount : l.accountTitle),
      ),
      body: SafeArea(
        child: _busy
            ? LoadingView(message: l.loading)
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                children: [
                  if (!widget.startInLogin && !_emailOpen) ...[
                    Text(
                      widget.onboarding
                          ? l.accountSubtitleNew
                          : l.accountSubtitle,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 12),
                    for (final (icon, text) in [
                      (Icons.chat_bubble_rounded, l.accountPerkMessages),
                      (Icons.mic_rounded, l.accountPerkVoice),
                      (Icons.people_alt_rounded, l.accountPerkFriends),
                      (Icons.photo_camera_rounded, l.accountPerkPhoto),
                      (Icons.cloud_done_rounded, l.accountPerkSave),
                    ])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Icon(icon, color: AppColors.amber),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                text,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 18),
                  ],
                  FutureBuilder<List<String>>(
                    future: _providers,
                    builder: (context, snap) {
                      final providers = snap.data ?? const <String>[];
                      return Column(
                        children: [
                          for (final p in const [
                            'google',
                            'apple',
                            'facebook',
                            'discord',
                          ])
                            if (providers.contains(p))
                              _ProviderButton(
                                provider: p,
                                label: switch (p) {
                                  'google' => l.signInGoogle,
                                  'apple' => l.signInApple,
                                  'facebook' => l.signInFacebook,
                                  _ => l.signInDiscord,
                                },
                                onTap: () => _social(p),
                              ),
                        ],
                      );
                    },
                  ),
                  _ProviderButton(
                    provider: 'email',
                    label: l.signInEmail,
                    onTap: () => setState(() => _emailOpen = !_emailOpen),
                  ),
                  if (_emailOpen) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: InputDecoration(
                        hintText: l.emailLabel,
                        prefixIcon: const Icon(Icons.alternate_email_rounded),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _password,
                      obscureText: true,
                      decoration: InputDecoration(
                        hintText: l.passwordHint,
                        prefixIcon: const Icon(Icons.lock_rounded),
                      ),
                      onSubmitted: (_) => _submitEmail(),
                    ),
                    const SizedBox(height: 14),
                    NeonButton(
                      label: _login ? l.signInBtn : l.createAccountBtn,
                      onPressed: _submitEmail,
                    ),
                    TextButton(
                      onPressed: () => setState(() => _login = !_login),
                      child: Text(_login ? l.createAccountBtn : l.haveAccount),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _ProviderButton extends StatelessWidget {
  const _ProviderButton({
    required this.provider,
    required this.label,
    required this.onTap,
  });

  final String provider;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Widget icon) = switch (provider) {
      'google' => (
        Colors.white,
        const Color(0xFF3C4043),
        const Text(
          'G',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Color(0xFF4285F4),
          ),
        ),
      ),
      'apple' => (
        Colors.black,
        Colors.white,
        const Icon(Icons.apple, color: Colors.white, size: 28),
      ),
      'facebook' => (
        const Color(0xFF1877F2),
        Colors.white,
        const Text(
          'f',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ),
      'discord' => (
        const Color(0xFF5865F2),
        Colors.white,
        const Icon(Icons.sports_esports_rounded, color: Colors.white),
      ),
      _ => (
        Colors.white.withValues(alpha: 0.2),
        Colors.white,
        const Icon(Icons.mail_rounded, color: Colors.white),
      ),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                SizedBox(width: 32, child: Center(child: icon)),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown in place of a feature that needs an account.
class AccountRequiredView extends StatelessWidget {
  const AccountRequiredView({super.key, this.onCreated});

  final VoidCallback? onCreated;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return EmptyState(
      icon: 'heart',
      title: l.accountRequired,
      message: l.accountRequiredHint,
      actionLabel: l.createAccountAction,
      onAction: () async {
        if (await requireAccount(context)) onCreated?.call();
      },
    );
  }
}
