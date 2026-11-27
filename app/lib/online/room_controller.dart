import 'dart:async';

import 'package:flutter/foundation.dart';

import 'api.dart';
import 'models.dart';
import 'online_session.dart';
import 'realtime.dart';

/// What the screen shows.
enum OnlinePhase { lobby, drawing, playing, collecting, review, finished }

/// Live state of one online room. The server is the referee: this class
/// keeps a clock in sync with it, sends answers on time and applies the
/// snapshots received through the socket.
class RoomController extends ChangeNotifier {
  RoomController(this.session, RoomBundle bundle)
    : state = bundle.room,
      messages = [...bundle.messages] {
    _offset = state.serverNow - DateTime.now().millisecondsSinceEpoch;
    _channel = 'presence-room.${state.code}';
    final rt = session.realtime;
    if (rt != null) {
      rt.subscribe(_channel);
      _sub = rt.events.listen(_onEvent);
      _conn = rt.connection.listen((up) {
        if (up) refresh();
      });
    }
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  final OnlineSession session;
  RoomState state;
  final List<ChatMessage> messages;
  late final String _channel;
  StreamSubscription<RealtimeEvent>? _sub;
  StreamSubscription<bool>? _conn;
  Timer? _ticker;
  int _offset = 0;
  int _lastRefresh = 0;
  int _unread = 0;
  bool _closed = false;

  /// Answers typed for the current round.
  final Map<String, String> answers = {};
  int _answersRound = 0;
  final Set<int> _submittedRounds = {};

  /// Short message for a toast ("Léa a rejoint", "Tom a dit STOP"...).
  final notices = StreamController<(String, Map<String, dynamic>)>.broadcast();
  String? lastError;
  bool busy = false;

  Api get _api => session.api!;
  int get myId => session.me!.id;
  bool get isHost => state.hostId == myId;
  int get now => DateTime.now().millisecondsSinceEpoch + _offset;
  int get unread => _unread;
  void markRead() {
    _unread = 0;
    notifyListeners();
  }

  OnlinePhase get phase {
    if (state.status == 'waiting') return OnlinePhase.lobby;
    if (state.status == 'finished') return OnlinePhase.finished;
    final r = state.round;
    if (r == null) return OnlinePhase.lobby;
    if (r.status == 'review') return OnlinePhase.review;
    if (r.status == 'collecting') return OnlinePhase.collecting;
    if (now < r.startsAt) return OnlinePhase.drawing;
    if (now >= r.endsAt) return OnlinePhase.collecting;
    return OnlinePhase.playing;
  }

  int get secondsLeft {
    final r = state.round;
    if (r == null) return 0;
    return ((r.endsAt - now) / 1000).ceil().clamp(0, 999);
  }

  int get roundSeconds => state.settings['round_seconds'] as int? ?? 90;

  bool get canStop =>
      phase == OnlinePhase.playing &&
      state.categories.every((c) => (answers[c.id] ?? '').trim().isNotEmpty);

  bool get submitted =>
      state.round != null &&
      (_submittedRounds.contains(state.round!.number) ||
          state.round!.submitted.contains(myId));

  // ------------------------------------------------------------ incoming

  void _apply(RoomState next) {
    if (next.serverNow < state.serverNow) return; // older snapshot
    _offset = next.serverNow - DateTime.now().millisecondsSinceEpoch;
    state = next;
    final n = next.round?.number ?? 0;
    if (n != _answersRound) {
      _answersRound = n;
      answers.clear();
    }
    notifyListeners();
  }

  void _onEvent(RealtimeEvent e) {
    if (e.channel != _channel || _closed) return;
    if (e.name == 'chat.message') {
      final m = ChatMessage.fromJson(e.data['message'] as Map<String, dynamic>);
      if (!messages.any((x) => x.id == m.id)) {
        messages.add(m);
        if (m.userId != myId) _unread++;
        notices.add(('chat', {'message': m}));
      }
      notifyListeners();
      return;
    }
    final room = e.data['room'];
    if (room is Map<String, dynamic>) _apply(RoomState.fromJson(room));
    notices.add((e.name, e.data));
  }

  void _tick() {
    if (_closed) return;
    final r = state.round;
    if (state.status == 'playing' && r != null && r.status != 'review') {
      final t = now;
      // Time is up, or someone said STOP: send what we have.
      if (!submitted && (r.status == 'collecting' || t >= r.endsAt)) {
        _submit();
      }
      // The server closes late rounds on any request: nudge it.
      final deadline = (r.collectUntil ?? r.endsAt + 5000) + 1500;
      if (t > deadline && t - _lastRefresh > 2000) refresh();
      notifyListeners();
    } else if (session.realtime?.isConnected != true &&
        DateTime.now().millisecondsSinceEpoch - _lastRefresh > 3000) {
      refresh(); // no socket: poll
    }
  }

  Future<void> refresh() async {
    _lastRefresh = DateTime.now().millisecondsSinceEpoch;
    try {
      final b = RoomBundle.fromJson(await _api.get('rooms/${state.code}'));
      _apply(b.room);
      for (final m in b.messages) {
        if (!messages.any((x) => x.id == m.id)) messages.add(m);
      }
    } catch (_) {}
  }

  // ------------------------------------------------------------- actions

  Future<bool> _run(Future<dynamic> Function() call) async {
    busy = true;
    lastError = null;
    notifyListeners();
    try {
      final res = await call();
      if (res is Map<String, dynamic> && res['room'] != null) {
        _apply(RoomState.fromJson(res['room'] as Map<String, dynamic>));
      }
      return true;
    } on ApiException catch (e) {
      lastError = e.code;
      return false;
    } catch (e) {
      lastError = 'network';
      return false;
    } finally {
      busy = false;
      if (!_closed) notifyListeners();
    }
  }

  void setAnswer(String categoryId, String value) {
    answers[categoryId] = value;
    notifyListeners();
  }

  Future<bool> start() => _run(() => _api.post('rooms/${state.code}/start'));

  Future<bool> stop() async {
    if (!canStop) return false;
    final round = state.round!.number;
    _submittedRounds.add(round);
    final ok = await _run(
      () => _api.post('rooms/${state.code}/stop', {'answers': answers}),
    );
    if (!ok) _submittedRounds.remove(round);
    return ok;
  }

  Future<void> _submit() async {
    final round = state.round!.number;
    if (!_submittedRounds.add(round)) return;
    final ok = await _run(
      () => _api.post('rooms/${state.code}/answers', {'answers': answers}),
    );
    // "round_still_running": our clock was early, try again later.
    if (!ok && lastError == 'round_still_running') {
      _submittedRounds.remove(round);
    }
  }

  Future<bool> contest(int answerId) =>
      _run(() => _api.post('answers/$answerId/contest')).then((ok) {
        refresh();
        return ok;
      });

  Future<bool> vote(int answerId, bool accept) =>
      _run(() => _api.post('answers/$answerId/vote', {'accept': accept}))
          .then((ok) {
            refresh();
            return ok;
          });

  Future<bool> next() => _run(() => _api.post('rooms/${state.code}/next'));

  Future<bool> updateSettings(Map<String, dynamic> settings) =>
      _run(() => _api.patch('rooms/${state.code}/settings', settings));

  Future<void> send(String body) async {
    if (body.trim().isEmpty) return;
    await _run(() async {
      final res = await _api.post('rooms/${state.code}/messages', {
        'body': body,
      });
      final m = ChatMessage.fromJson(res['message'] as Map<String, dynamic>);
      if (!messages.any((x) => x.id == m.id)) messages.add(m);
    });
  }

  Future<void> leave() async {
    try {
      await _api.post('rooms/${state.code}/leave');
    } catch (_) {}
  }

  @override
  void dispose() {
    _closed = true;
    _ticker?.cancel();
    _sub?.cancel();
    _conn?.cancel();
    session.realtime?.unsubscribe(_channel);
    notices.close();
    super.dispose();
  }
}
