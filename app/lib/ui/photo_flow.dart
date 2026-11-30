import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../online/online_session.dart';
import '../online/ui/account_screen.dart';
import 'helpers.dart';

/// Picks a picture (gallery or camera), shrinks it and uploads it as the
/// player's profile photo. Needs the online account (pictures are shown to
/// the other players).
Future<bool> pickProfilePhoto(BuildContext context, ImageSource source) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  if (!await requireAccount(context) || !context.mounted) return false;
  final session = context.read<OnlineSession>();
  try {
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 640,
      maxHeight: 640,
      imageQuality: 82,
    );
    if (file == null) return false;
    final bytes = await file.readAsBytes();
    await session.uploadPhoto(
      bytes,
      file.name.isEmpty ? 'photo.jpg' : file.name,
    );
    return true;
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l.photoFailed)));
    return false;
  }
}
