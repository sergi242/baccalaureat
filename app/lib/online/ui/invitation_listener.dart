import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ui/helpers.dart';
import '../../ui/widgets/avatars.dart';
import '../../ui/widgets/neon.dart';
import '../../push/push_service.dart';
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
  StreamSubscription<MatchReady>? _matchSub;
  StreamSubscription<PushMessage>? _pushSub;
  StreamSubscription<PushMessage>? _openedSub;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final session = context.read<OnlineSession>();
    _sub ??= session.invitations.listen(_show);
    _matchSub ??= session.matchReady.listen(_showMatch);
    // Push: banner while the app is open, jump to the room when tapped.
    _pushSub ??= session.push.foreground.listen(_banner);
    _openedSub ??= session.push.opened.listen(_openFromPush);
  }

  void _show(Invitation invitation) {
    final navContext = widget.navigatorKey.currentContext;
    if (navContext == null) return;
    final l = navContext.l10n;
    showDialog<void>(
      context: navContext,
      builder: (ctx) => AlertDialog(
        icon: AvatarBubble(invitation.from.avatar, size: 64),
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

  void _banner(PushMessage m) {
    final navContext = widget.navigatorKey.currentContext;
    if (navContext == null) return;
    ScaffoldMessenger.of(navContext).showSnackBar(
      SnackBar(
        content: Text(m.body.isEmpty ? m.title : '${m.title}: ${m.body}'),
        action: m.code == null
            ? null
            : SnackBarAction(
                label: navContext.l10n.join,
                onPressed: () => _openFromPush(m),
              ),
      ),
    );
  }

  void _openFromPush(PushMessage m) {
    final navContext = widget.navigatorKey.currentContext;
    final code = m.code;
    if (navContext == null || code == null) return;
    if (m.type == 'invite' || m.type == 'match_ready') {
      openRoom(navContext, (s) => s.joinRoom(code));
    }
  }

  /// "Your match is ready": jump straight into the tournament match.
  void _showMatch(MatchReady match) {
    final navContext = widget.navigatorKey.currentContext;
    if (navContext == null) return;
    final l = navContext.l10n;
    showDialog<void>(
      context: navContext,
      builder: (ctx) => AlertDialog(
        icon: const Icon3D('trophy', size: 64),
        title: Text(l.matchReady),
        content: Text(l.matchDeadline(120)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              openRoom(navContext, (s) => s.joinRoom(match.roomCode));
            },
            child: Text(l.playMatch),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pushSub?.cancel();
    _openedSub?.cancel();
    _matchSub?.cancel();
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
