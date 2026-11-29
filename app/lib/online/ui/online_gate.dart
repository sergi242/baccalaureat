import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/avatars.dart';
import '../api.dart';
import '../models.dart';
import '../online_session.dart';
import 'online_room_screen.dart';

const _countries = [
  'FR', 'BE', 'CH', 'CA', 'LU', 'MC', 'MA', 'DZ', 'TN', 'SN', 'CI', 'CM', //
  'ML', 'CD', 'HT', 'US', 'GB', 'IE', 'ES', 'MX', 'AR', 'CO', 'CL', 'PE',
  'PT', 'BR', 'AO', 'MZ', 'DE', 'IT',
];

String onlineErrorText(AppLocalizations l, Object error) {
  final code = error is ApiException ? error.code : '';
  return switch (code) {
    'game_already_started' => l.errGameStarted,
    'room_full' => l.errRoomFull,
    'unknown_code' || 'http_404' => l.errNotFound,
    'need_two_players' => l.needTwoPlayers,
    'need_three_players' => l.needThreePlayers,
    'tournament_started' => l.errTournamentStarted,
    'tournament_full' => l.errTournamentFull,
    'not_in_tournament_match' => l.errGameStarted,
    'min_three_categories' => l.minCategories,
    _ => error is ApiException ? l.errGeneric : l.onlineError,
  };
}

void showError(BuildContext context, Object error) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(onlineErrorText(context.l10n, error))));
}

/// Signs in to the server (asking for the country the first time).
/// Returns false when offline or cancelled.
Future<bool> ensureOnline(BuildContext context) async {
  final session = context.read<OnlineSession>();
  final language = context.gameLanguage;
  if (session.isReady) return true;
  final l = context.l10n;

  Future<void> connect([String? country]) => _withSpinner(
    context,
    l.onlineConnecting,
    session.connect(language: language, country: country),
  );

  await connect();
  if (!context.mounted) return false;
  if (session.status == OnlineStatus.needsCountry) {
    final country = await _pickCountry(context);
    if (country == null || !context.mounted) return false;
    await connect(country);
  }
  if (!context.mounted) return false;
  if (session.status == OnlineStatus.error) {
    final retry = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.wifi_off_rounded, color: AppColors.red),
        title: Text(l.onlineSection),
        content: Text(l.onlineError),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.retry),
          ),
        ],
      ),
    );
    if (retry == true && context.mounted) return ensureOnline(context);
    return false;
  }
  return session.isReady;
}

Future<T> _withSpinner<T>(
  BuildContext context,
  String text,
  Future<T> future,
) async {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(width: 18),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    ),
  );
  try {
    return await future;
  } finally {
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  }
}

Future<String?> _pickCountry(BuildContext context) {
  final l = context.l10n;
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.panel,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.chooseCountry, style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in _countries)
                  ActionChip(
                    avatar: FlagIcon(c, size: 20),
                    label: Text(c),
                    onPressed: () => Navigator.pop(ctx, c),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Signs in, runs [action] (create / join / matchmaking) and opens the room
/// over the whole app (the bottom bar hides during a match). Returns false
/// when the room could not be opened.
Future<bool> openRoom(
  BuildContext context,
  Future<RoomBundle> Function(OnlineSession session) action,
) async {
  if (!await ensureOnline(context) || !context.mounted) return false;
  final session = context.read<OnlineSession>();
  try {
    final bundle = await _withSpinner(
      context,
      context.l10n.onlineConnecting,
      action(session),
    );
    if (!context.mounted) return false;
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(builder: (_) => OnlineRoomScreen(bundle: bundle)),
    );
    return true;
  } catch (e) {
    if (context.mounted) showError(context, e);
    return false;
  }
}

Future<void> joinWithCodeDialog(BuildContext context) async {
  final l = context.l10n;
  final controller = TextEditingController();
  final code = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.joinRoom),
      content: TextField(
        controller: controller,
        autofocus: true,
        maxLength: 6,
        textCapitalization: TextCapitalization.characters,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w900,
          letterSpacing: 8,
        ),
        decoration: InputDecoration(hintText: l.roomCodeHint, counterText: ''),
        onSubmitted: (v) => Navigator.pop(ctx, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, controller.text),
          child: Text(l.join),
        ),
      ],
    ),
  );
  if (code == null || code.trim().length != 6 || !context.mounted) return;
  await openRoom(context, (s) => s.joinRoom(code));
}
