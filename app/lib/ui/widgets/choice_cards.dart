import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/category.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import 'avatars.dart';
import 'neon.dart';

/// A big tappable card to pick one option with the thumb.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;

  /// Name of a colored icon (assets/icons).
  final String? icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: title,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? Colors.white.withValues(alpha: 0.28)
                : Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: selected
                  ? AppColors.amber
                  : Colors.white.withValues(alpha: 0.22),
              width: selected ? 3 : 1.5,
            ),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon3D(icon!, size: 40),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: selected ? 1 : 0,
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.amber,
                  size: 28,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row of big value tiles (timer, number of rounds...). 44 dp tall at
/// least, so they are easy to hit.
class ValueTiles<T> extends StatelessWidget {
  const ValueTiles({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
  });

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final v in values)
          Semantics(
            button: true,
            selected: v == selected,
            label: label(v),
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(v);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                constraints: const BoxConstraints(minWidth: 72, minHeight: 52),
                padding: const EdgeInsets.symmetric(horizontal: 18),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: v == selected
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: v == selected
                        ? AppColors.amber
                        : Colors.white.withValues(alpha: 0.25),
                    width: v == selected ? 3 : 1.5,
                  ),
                ),
                child: Text(
                  label(v),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: v == selected ? AppColors.bgBottom : Colors.white,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Category packs (quick choice) the player can then fine-tune.
const categoryPresets = <String, List<String>>{
  'classic': [
    'first_name',
    'country',
    'city',
    'animal',
    'job',
    'fruit',
    'object',
    'brand', //
  ],
  'travel': ['country', 'city', 'animal', 'food', 'brand'],
  'pop': [
    'celebrity',
    'film',
    'series',
    'music',
    'fictional_character',
    'brand',
  ],
  'sport': [
    'sport',
    'football_club',
    'footballer',
    'celebrity',
    'country',
    'city',
  ],
  'express': ['first_name', 'country', 'animal'],
};

String presetLabel(AppLocalizations l, String preset) => switch (preset) {
  'classic' => l.presetClassic,
  'travel' => l.presetTravel,
  'pop' => l.presetPop,
  'sport' => l.presetSport,
  'express' => l.presetExpress,
  _ => l.presetCustom,
};

const _presetIcons = {
  'classic': 'puzzle',
  'travel': 'globe',
  'pop': 'star',
  'sport': 'trophy',
  'express': 'clock',
};

/// Name of the preset matching [selected] exactly, or `custom`.
String presetOf(Set<String> selected, List<Category> all) {
  final builtIn = {
    for (final c in all)
      if (!c.custom) c.id,
  };
  for (final e in categoryPresets.entries) {
    final ids = e.value.where(builtIn.contains).toSet();
    if (ids.length == selected.length && ids.containsAll(selected)) {
      return e.key;
    }
  }
  return 'custom';
}

/// Step content: pick a pack, then adjust category by category.
class CategoryStepBody extends StatelessWidget {
  const CategoryStepBody({
    super.key,
    required this.all,
    required this.selected,
    required this.onChanged,
    this.onAddCustom,
  });

  final List<Category> all;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final VoidCallback? onAddCustom;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final current = presetOf(selected, all);
    final available = {for (final c in all) c.id};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final e in categoryPresets.entries)
              _PresetTile(
                label: presetLabel(l, e.key),
                icon: _presetIcons[e.key]!,
                selected: current == e.key,
                onTap: () => onChanged({
                  ...e.value.where(available.contains),
                  // Keep the custom categories the player already chose.
                  ...selected.where((id) => id.startsWith('custom:')),
                }),
              ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                current == 'custom' ? l.presetCustom : presetLabel(l, current),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            Pill(
              l.categoriesCount(selected.length),
              color: selected.length >= 3 ? AppColors.cyan : AppColors.red,
            ),
          ],
        ),
        const SizedBox(height: 14),
        // The long list of categories lives in its own sheet: the step stays
        // one short page.
        OutlinedButton.icon(
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            useRootNavigator: true,
            isScrollControlled: true,
            backgroundColor: AppColors.panel,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            builder: (_) => _CategorySheet(
              all: all,
              selected: selected,
              onChanged: onChanged,
              onAddCustom: onAddCustom,
            ),
          ),
          icon: const Icon(Icons.tune_rounded),
          label: Text(l.categoriesPickEach),
        ),
      ],
    );
  }
}

/// All categories as chips, in a sheet that scrolls (a catalog).
class _CategorySheet extends StatefulWidget {
  const _CategorySheet({
    required this.all,
    required this.selected,
    required this.onChanged,
    this.onAddCustom,
  });

  final List<Category> all;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final VoidCallback? onAddCustom;

  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  late Set<String> _selected = {...widget.selected};

  void _set(Set<String> value) {
    setState(() => _selected = value);
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.92,
      builder: (context, scroll) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.categoriesPickEach,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Pill(
                  l.categoriesCount(_selected.length),
                  color: _selected.length >= 3 ? AppColors.cyan : AppColors.red,
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in widget.all)
                    FilterChip(
                      avatar: c.custom
                          ? const Icon(Icons.edit_rounded, size: 16)
                          : null,
                      label: Text(c.name),
                      selected: _selected.contains(c.id),
                      onSelected: (v) => _set(
                        v
                            ? {..._selected, c.id}
                            : ({..._selected}..remove(c.id)),
                      ),
                    ),
                  if (widget.onAddCustom != null)
                    ActionChip(
                      avatar: const Icon(
                        Icons.add_rounded,
                        color: AppColors.cyan,
                      ),
                      label: Text(l.addCategory),
                      onPressed: () {
                        Navigator.pop(context);
                        widget.onAddCustom!();
                      },
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: SafeArea(
              top: false,
              child: FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l.save),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 104,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? Colors.white.withValues(alpha: 0.3)
                : Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? AppColors.amber
                  : Colors.white.withValues(alpha: 0.22),
              width: selected ? 3 : 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon3D(icon, size: 36),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
