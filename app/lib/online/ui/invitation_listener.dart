import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ui/helpers.dart';
import '../online_session.dart';
import 'online_gate.dart';

/// Shows invitations from friends wherever the player is in the app.
class InvitationListener extends StatefulWidget {
  const InvitationListener({
    super.key,
    required this.navigatorKey,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  State<InvitationListener> createState() => _InvitationListenerState();
}

class _InvitationListenerState extends State<InvitationListener> {
  StreamSubscription<Invitation>? _sub;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sub ??= context.read<OnlineSession>().invitations.listen(_show);
  }

  void _show(Invitation invitation) {
    final navContext = widget.navigatorKey.currentContext;
    if (navContext == null) return;
    final l = navContext.l10n;
    showDialog<void>(
      context: navContext,
      builder: (ctx) => AlertDialog(
        icon: Text(
          invitation.from.avatar,
          style: const TextStyle(fontSize: 42),
        ),
        title: Text(l.invitationFrom(invitation.from.name)),
        content: Text(
          invitation.code,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            letterSpacing: 6,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              openRoom(navContext, (s) => s.joinRoom(invitation.code));
            },
            child: Text(l.join),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
