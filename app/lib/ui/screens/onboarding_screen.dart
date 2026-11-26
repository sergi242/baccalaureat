import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/profile_controller.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/identity_editor.dart';
import '../widgets/neon.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pseudo = TextEditingController();
  String _avatar = ProfileController.avatars.first;

  @override
  void initState() {
    super.initState();
    _pseudo.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _pseudo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          children: [
            const Center(child: _Logo()),
            const SizedBox(height: 10),
            Center(
              child: Text(
                l.tagline,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 40),
            Text(
              l.welcomeTitle,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            IdentityEditor(
              controller: _pseudo,
              avatar: _avatar,
              onAvatar: (a) => setState(() => _avatar = a),
            ),
            const SizedBox(height: 36),
            NeonButton(
              label: l.letsGo,
              icon: Icons.rocket_launch_rounded,
              onPressed: _pseudo.text.trim().isEmpty
                  ? null
                  : () => context.read<ProfileController>().setIdentity(
                      pseudo: _pseudo.text,
                      avatar: _avatar,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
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
                boxShadow: [
                  BoxShadow(
                    color: AppColors.violet.withValues(alpha: 0.4),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: Text(
                ch,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
