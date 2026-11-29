import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/profile_controller.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/avatars.dart';
import '../widgets/neon.dart';
import '../widgets/wizard.dart';

/// First launch: three short steps (name, avatar, summary).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final WizardData _data = WizardData(
    'onboarding',
    defaults: {'pseudo': '', 'avatar': 'p01'},
  );

  @override
  void dispose() {
    _data.dispose();
    super.dispose();
  }

  String get _pseudo => _data.get('pseudo', '').trim();
  String get _avatar => _data.get('avatar', 'p01');

  Future<bool> _finish() async {
    context.read<ProfileController>().setIdentity(
      pseudo: _pseudo,
      avatar: _avatar,
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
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
