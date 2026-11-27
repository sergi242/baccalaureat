import 'package:material_ui/material_ui.dart';

import '../../core/text_utils.dart';
import '../theme/app_theme.dart';

class LetterBadge extends StatelessWidget {
  const LetterBadge(this.letter, {super.key});

  final String letter;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.pink.withValues(alpha: 0.5),
            blurRadius: 14,
          ),
        ],
      ),
      child: Text(
        letter,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 34,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class AnswerField extends StatelessWidget {
  const AnswerField({
    super.key,
    required this.label,
    required this.letter,
    required this.controller,
    required this.focusNode,
    required this.isLast,
    required this.onChanged,
    required this.onSubmitted,
  });

  final String label;
  final String letter;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isLast;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final text = controller.text;
    final filled = answerKey(text).isNotEmpty;
    final good = filled && startsWithLetter(text, letter);
    final color = !filled
        ? AppColors.outline
        : good
        ? AppColors.green
        : AppColors.red;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 6),
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.textMuted,
            ),
          ),
        ),
        TextField(
          controller: controller,
          focusNode: focusNode,
          onChanged: onChanged,
          // Focus moves only through [onSubmitted]: the default "next"
          // action would move it a second time and drop keystrokes.
          onEditingComplete: () {},
          onSubmitted: (_) => onSubmitted(),
          textCapitalization: TextCapitalization.words,
          autocorrect: false,
          textInputAction: isLast ? TextInputAction.done : TextInputAction.next,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            hintText: '$letter…',
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: color, width: filled ? 2 : 1),
            ),
            suffixIcon: filled
                ? Icon(
                    good ? Icons.check_circle_rounded : Icons.error_rounded,
                    color: color,
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

class Toast extends StatelessWidget {
  const Toast(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 250),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, -10 * (1 - t)),
          child: child,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.green),
          boxShadow: [
            BoxShadow(
              color: AppColors.green.withValues(alpha: 0.3),
              blurRadius: 14,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bolt_rounded, color: AppColors.green, size: 18),
            const SizedBox(width: 6),
            Text(text, style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}
