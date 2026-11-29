import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/settings_controller.dart';
import '../helpers.dart';

/// Asks for a category name and saves it in the settings. Returns the name,
/// or null when cancelled.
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
