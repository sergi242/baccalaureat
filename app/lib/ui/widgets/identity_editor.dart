import 'package:material_ui/material_ui.dart';

import '../../state/profile_controller.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import 'neon.dart';

/// Nickname field and avatar grid, used by onboarding and profile edit.
class IdentityEditor extends StatelessWidget {
  const IdentityEditor({
    super.key,
    required this.controller,
    required this.avatar,
    required this.onAvatar,
  });

  final TextEditingController controller;
  final String avatar;
  final ValueChanged<String> onAvatar;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l.choosePseudo, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          maxLength: 16,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            hintText: l.pseudoHint,
            counterText: '',
            prefixIcon: const Icon(Icons.person_rounded),
          ),
        ),
        const SizedBox(height: 22),
        Text(l.chooseAvatar, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final a in ProfileController.avatars)
              GestureDetector(
                onTap: () => onAvatar(a),
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 180),
                  scale: a == avatar ? 1.12 : 1,
                  child: AvatarBubble(
                    a,
                    size: 58,
                    ring: a == avatar ? AppColors.amber : Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
