import 'dart:async';

import 'package:flutter/foundation.dart';

import 'api.dart';
import 'online_session.dart';
import 'tournament_models.dart';

/// Live state of one tournament: snapshots arrive on the private channel,
/// and a slow poll covers a missed event.
class TournamentController extends ChangeNotifier {
  TournamentController(this.session, TournamentState initial)
    : state = initial {
    _offset = state.serverNow - DateTime.now().millisecondsSinceEpoch;
    final rt = session.realtime;
    if (rt != null) {
      rt.subscribe(_channel);
      _sub = rt.events.listen((e) {
        final t = e.data['tournament'];
        if (e.channel == _channel && t is Map<String, dynamic>) {
          _apply(TournamentState.fromJson(t));
        }
      });
    }
    _poll = Timer.periodic(const Duration(seconds: 5), (_) => refresh());
    _tick = Timer.periodic(
      const Duration(seconds: 1),
      (_) => notifyListeners(),
    );
  }

  final OnlineSession session;
  TournamentState state;
  String? lastError;
  bool busy = false;
  int _offset = 0;
  bool _closed = false;
  StreamSubscription<dynamic>? _sub;
  Timer? _poll;
  Timer? _tick;

  String get _channel => 'private-tournament.${state.code}';
  int get myId => session.me!.id;
  bool get isHost => state.hostId == myId;
  int get now => DateTime.now().millisecondsSinceEpoch + _offset;

  /// Seconds left before a no-show is declared in my open match.
  int? get joinSecondsLeft {
    final until = state.myOpenMatch(myId)?.readyUntil;
    return until == null ? null : ((until - now) / 1000).ceil().clamp(0, 999);
  }

  void _apply(TournamentState next) {
    if (next.serverNow < state.serverNow) return;
    _offset = next.serverNow - DateTime.now().millisecondsSinceEpoch;
    state = next;
    if (!_closed) notifyListeners();
  }

  Future<void> refresh() async {
    try {
      _apply(await session.tournament(state.code));
    } catch (_) {}
  }

  Future<bool> start() async {
    busy = true;
    lastError = null;
    notifyListeners();
    try {
      _apply(await session.startTournament(state.code));
      return true;
    } on ApiException catch (e) {
      lastError = e.code;
      return false;
    } catch (_) {
      lastError = 'network';
      return false;
    } finally {
      busy = false;
      if (!_closed) notifyListeners();
    }
  }

  Future<void> leave() async {
    try {
      await session.leaveTournament(state.code);
    } catch (_) {}
  }

  @override
  void dispose() {
    _closed = true;
    _poll?.cancel();
    _tick?.cancel();
    _sub?.cancel();
    session.realtime?.unsubscribe(_channel);
    super.dispose();
  }
}
