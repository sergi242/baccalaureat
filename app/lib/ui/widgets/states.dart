import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../online/online_session.dart';
import '../../online/ui/online_gate.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import 'avatars.dart';
import 'neon.dart';

/// Nothing to show yet: say why and offer the next step.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  /// Name of a colored icon (assets/icons).
  final String icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon3D(icon, size: 84),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              NeonButton(
                label: actionLabel!,
                onPressed: onAction,
                expand: false,
                height: 52,
                fontSize: 18,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Three bouncing letter tiles, instead of a bare spinner.
class LoadingView extends StatefulWidget {
  const LoadingView({super.key, this.message});

  final String? message;

  @override
  State<LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<LoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, ch) in 'ABC'.split('').indexed)
                AnimatedBuilder(
                  animation: _c,
                  builder: (context, child) {
                    final t = still ? 0.0 : ((_c.value - i * 0.18) % 1.0);
                    final lift = t < 0.5 ? (t * 2) : (2 - t * 2);
                    return Transform.translate(
                      offset: Offset(0, -14 * Curves.easeInOut.transform(lift)),
                      child: child,
                    );
                  },
                  child: Container(
                    width: 44,
                    height: 50,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border(
                        bottom: BorderSide(
                          color: [
                            AppColors.cyan,
                            AppColors.amber,
                            AppColors.green,
                          ][i],
                          width: 5,
                        ),
                      ),
                    ),
                    child: Text(
                      ch,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: AppColors.bgBottom,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (widget.message != null) ...[
            const SizedBox(height: 18),
            Text(
              widget.message!,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }
}

/// A short pill-shaped tab bar (2 to 4 labels): one section per tab, each
/// built to fit the screen.
class PillTabs extends StatelessWidget {
  const PillTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          for (final (i, label) in labels.indexed)
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                label: label,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (i == index) return;
                    HapticFeedback.selectionClick();
                    onChanged(i);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == index ? Colors.white : Colors.transparent,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: i == index ? AppColors.bgBottom : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Screen title row for tab roots (no back button).
class TabHeader extends StatelessWidget {
  const TabHeader({super.key, required this.title, this.icon, this.trailing});

  final String title;
  final String? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 8),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon3D(icon!, size: 40),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Shows [child] once the player is signed in to the online server, and a
/// clear way to connect before that.
class OnlineRequired extends StatelessWidget {
  const OnlineRequired({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final session = context.watch<OnlineSession>();
    if (session.isReady) return child;
    if (session.status == OnlineStatus.connecting) {
      return LoadingView(message: l.onlineConnecting);
    }
    return EmptyState(
      icon: 'globe',
      title: l.navCommunity,
      message: session.status == OnlineStatus.error
          ? l.onlineError
          : l.needOnline,
      actionLabel: session.status == OnlineStatus.error ? l.retry : l.connect,
      onAction: () => ensureOnline(context),
    );
  }
}
