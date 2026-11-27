import 'dart:async';

import 'api.dart';
import 'models.dart';
import 'online_session.dart';
import 'realtime.dart';

/// Something that happened in the room (same names online and nearby).
class TransportEvent {
  TransportEvent(this.name, this.data);
  final String name;
  final Map<String, dynamic> data;
}

/// How a room talks to its referee: the online server, or the phone that
/// hosts a nearby game. Actions: start, stop, answers, next, settings,
/// leave, message, contest, vote.
abstract class RoomTransport {
  int get myId;

  /// Online rooms support invitations and the server profile.
  bool get isOnline;
  Stream<TransportEvent> get events;
  Stream<bool> get connection;
  bool get isConnected;

  /// Runs an action. Returns the response (often `{'room': snapshot}`),
  /// throws [ApiException] when the referee refuses.
  Future<Map<String, dynamic>?> send(
    String action, [
    Map<String, dynamic> body = const {},
  ]);

  Future<RoomBundle> fetch();
  void dispose();
}

class OnlineTransport implements RoomTransport {
  OnlineTransport(this.session, this.code) {
    final rt = session.realtime;
    if (rt != null) {
      rt.subscribe(_channel);
      _sub = rt.events.listen((e) {
        if (e.channel == _channel) _events.add(TransportEvent(e.name, e.data));
      });
    }
  }

  final OnlineSession session;
  final String code;
  final _events = StreamController<TransportEvent>.broadcast();
  StreamSubscription<RealtimeEvent>? _sub;

  String get _channel => 'presence-room.$code';
  Api get _api => session.api!;

  @override
  int get myId => session.me!.id;
  @override
  bool get isOnline => true;
  @override
  Stream<TransportEvent> get events => _events.stream;
  @override
  Stream<bool> get connection =>
      session.realtime?.connection ?? const Stream.empty();
  @override
  bool get isConnected => session.realtime?.isConnected ?? false;

  @override
  Future<Map<String, dynamic>?> send(
    String action, [
    Map<String, dynamic> body = const {},
  ]) async {
    final room = 'rooms/$code';
    final res = await switch (action) {
      'settings' => _api.patch('$room/settings', body),
      'contest' => _api.post('answers/${body['id']}/contest'),
      'vote' => _api.post('answers/${body['id']}/vote', {
        'accept': body['accept'],
      }),
      'message' => _api.post('$room/messages', body),
      _ => _api.post('$room/$action', body),
    };
    return res is Map<String, dynamic> ? res : null;
  }

  @override
  Future<RoomBundle> fetch() async =>
      RoomBundle.fromJson(await _api.get('rooms/$code'));

  @override
  void dispose() {
    _sub?.cancel();
    session.realtime?.unsubscribe(_channel);
    _events.close();
  }
}
