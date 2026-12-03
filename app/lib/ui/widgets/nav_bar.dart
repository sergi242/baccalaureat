import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class NavItem {
  const NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badge = 0,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badge;
}

/// Fixed bottom bar: four sections around a raised, glowing Play button.
/// [items] holds the 4 sections; the Play button sits between the 2nd and
/// the 3rd.
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.items,
    required this.playLabel,
    required this.index,
    required this.onTap,
  });

  final List<NavItem> items;
  final String playLabel;

  /// 0..3 for the sections, [playIndex] for Play.
  final int index;
  final ValueChanged<int> onTap;

  /// Tab index of the Play button (between the 2nd and 3rd section).
  static const playIndex = 4;

  Widget _item(int i, NavItem item) {
    final selected = index == i;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: item.label,
        excludeSemantics: true,
        child: InkResponse(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap(i);
          },
          radius: 36,
          child: SizedBox(
            height: 64,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Badge(
                  isLabelVisible: item.badge > 0,
                  label: Text('${item.badge}'),
                  backgroundColor: AppColors.red,
                  child: AnimatedScale(
                    scale: selected ? 1.15 : 1,
                    duration: const Duration(milliseconds: 160),
                    child: Icon(
                      selected ? item.selectedIcon : item.icon,
                      size: 26,
                      color: selected ? Colors.white : AppColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? Colors.white : AppColors.textMuted,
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

  @override
  Widget build(BuildContext context) {
    final playing = index == playIndex;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.panel,
        boxShadow: [BoxShadow(color: Color(0x55000000), blurRadius: 14)],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                children: [
                  _item(0, items[0]),
                  _item(1, items[1]),
                  const SizedBox(width: 88), // room for the Play button
                  _item(2, items[2]),
                  _item(3, items[3]),
                ],
              ),
              Positioned(
                top: -26,
                left: 0,
                right: 0,
                child: Center(
                  child: Semantics(
                    button: true,
                    selected: playing,
                    label: playLabel,
                    excludeSemantics: true,
                    child: GestureDetector(
                      onTap: () {
                        HapticFeedback.mediumImpact();
                        onTap(playIndex);
                      },
                      child: AnimatedScale(
                        scale: playing ? 1.08 : 1,
                        duration: const Duration(milliseconds: 160),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AppColors.primaryGradient,
                                border: Border.all(
                                  color: AppColors.panel,
                                  width: 5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.pink.withValues(
                                      alpha: 0.55,
                                    ),
                                    blurRadius: 18,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                size: 44,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              playLabel,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: playing
                                    ? Colors.white
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
