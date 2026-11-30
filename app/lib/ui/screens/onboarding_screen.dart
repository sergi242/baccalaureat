import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../online/countries.dart';
import '../../online/online_session.dart';
import '../../online/ui/account_screen.dart';
import '../../online/ui/country_picker.dart';
import '../../state/profile_controller.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/avatars.dart';
import '../widgets/neon.dart';
import '../widgets/wizard.dart';

/// First launch: four short steps (name, country, avatar, summary).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  /// First screen: create an account, play without one, or sign in.
  bool _welcome = true;

  final WizardData _data = WizardData(
    'onboarding',
    defaults: {'pseudo': '', 'avatar': 'p01', 'country': _guessCountry()},
  );

  /// The phone's region, when it is one we have a flag for.
  static String _guessCountry() {
    final c = WidgetsBinding.instance.platformDispatcher.locale.countryCode;
    return isKnownCountry(c) ? c!.toUpperCase() : '';
  }

  @override
  void dispose() {
    _data.dispose();
    super.dispose();
  }

  String get _pseudo => _data.get('pseudo', '').trim();
  String get _avatar => _data.get('avatar', 'p01');
  String get _country => _data.get('country', '');

  Future<bool> _finish() async {
    context.read<OnlineSession>().setCountry(_country);
    context.read<ProfileController>().setIdentity(
      pseudo: _pseudo,
      avatar: _avatar,
    );
    return true;
  }

  /// Opens the account screen; a brand new account continues the profile
  /// setup with the name the account came with.
  Future<void> _account({bool login = false}) async {
    final session = context.read<OnlineSession>();
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AccountScreen(onboarding: true, startInLogin: login),
      ),
    );
    if (ok != true || !mounted) return;
    // An existing account fills the profile itself (the app switches to
    // the home screen). A new one goes on with the steps.
    final name = session.pendingName;
    if (name != null && !context.read<ProfileController>().hasPseudo) {
      _data.set('pseudo', name);
      final c = session.country;
      if (c != null && isKnownCountry(c)) _data.set('country', c);
      setState(() => _welcome = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_welcome) {
      return _WelcomeView(
        onCreate: _account,
        onLogin: () => _account(login: true),
        onGuest: () => setState(() => _welcome = false),
      );
    }
    return WizardScaffold(
      title: l.appTitle,
      data: _data,
      finishLabel: l.letsGo,
      onFinish: _finish,
      steps: [
        WizardStepDef(
          title: l.wizPseudoQ,
          subtitle: l.tagline,
          valid: () => _pseudo.isNotEmpty,
          builder: (context) => Column(
            children: [
              const _Logo(),
              const SizedBox(height: 28),
              _PseudoField(
                initial: _data.get('pseudo', ''),
                hint: l.pseudoHint,
                onChanged: (v) => _data.set('pseudo', v),
              ),
            ],
          ),
        ),
        WizardStepDef(
          title: l.wizCountryQ,
          subtitle: l.wizCountryHint,
          valid: () => _country.isNotEmpty,
          builder: (context) => Column(
            children: [
              CountryCard(
                code: _country.isEmpty ? null : _country,
                onChanged: (c) => _data.set('country', c),
              ),
            ],
          ),
        ),
        WizardStepDef(
          title: l.wizAvatarQ,
          builder: (context) => Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final a in avatarChoices)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _data.set('avatar', a);
                    },
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 160),
                      scale: a == _avatar ? 1.12 : 1,
                      child: AvatarBubble(
                        a,
                        size: 62,
                        ring: a == _avatar ? AppColors.amber : Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        WizardStepDef(
          title: l.wizReadyQ,
          subtitle: l.wizRecapIntro,
          builder: (context) => Column(
            children: [
              const SizedBox(height: 12),
              AvatarBubble(_avatar, size: 132, ring: AppColors.amber),
              const SizedBox(height: 16),
              Text(
                _pseudo,
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FlagIcon(_country, size: 30),
                  const SizedBox(width: 10),
                  Text(
                    countryName(_country, countryLang(context)),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PseudoField extends StatefulWidget {
  const _PseudoField({
    required this.initial,
    required this.hint,
    required this.onChanged,
  });

  final String initial;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<_PseudoField> createState() => _PseudoFieldState();
}

class _PseudoFieldState extends State<_PseudoField> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      maxLength: 16,
      autofocus: true,
      textCapitalization: TextCapitalization.words,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        hintText: widget.hint,
        counterText: '',
        prefixIcon: const Icon(Icons.person_rounded),
      ),
      onChanged: widget.onChanged,
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final (i, ch) in 'BAC'.split('').indexed)
          Transform.rotate(
            angle: (i - 1) * 0.12,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: [
                  AppColors.primaryGradient,
                  AppColors.coolGradient,
                  AppColors.warmGradient,
                ][i],
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(color: Color(0x44000000), offset: Offset(0, 4)),
                ],
              ),
              child: Text(
                ch,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// First screen: an account right away, a temporary one, or sign in.
class _WelcomeView extends StatelessWidget {
  const _WelcomeView({
    required this.onCreate,
    required this.onLogin,
    required this.onGuest,
  });

  final VoidCallback onCreate;
  final VoidCallback onLogin;
  final VoidCallback onGuest;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              const Spacer(),
              const _Logo(),
              const SizedBox(height: 28),
              Text(
                l.welcomeTitle2,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l.welcomeSub,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const Spacer(),
              NeonButton(
                label: l.createAccountAction,
                icon: Icons.person_add_alt_1_rounded,
                onPressed: onCreate,
              ),
              const SizedBox(height: 14),
              NeonButton(
                label: l.playWithoutAccount,
                gradient: AppColors.coolGradient,
                onPressed: onGuest,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: onLogin,
                child: Text(
                  l.haveAccount,
                  style: const TextStyle(fontSize: 17),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
