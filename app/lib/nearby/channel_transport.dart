import 'dart:async';
import 'dart:convert';

import '../online/api.dart' show ApiException;
import '../online/models.dart';
import '../online/transport.dart';
import 'channel.dart';

/// Client side of a nearby game over any [Channel] (the host phone's own
/// player uses it too, over an in-memory pair).
class ChannelTransport implements RoomTransport {
  ChannelTransport._(this._channel, this.myId);

  final Channel _channel;
  @override
  final int myId;
  final _events = StreamController<TransportEvent>.broadcast();
  final _connection = StreamController<bool>.broadcast();
  final Map<int, Completer<Map<String, dynamic>>> _pending = {};
  int _nextId = 1;
  bool _connected = true;

  /// Introduces the player and waits for the first snapshot.
  static Future<(ChannelTransport, RoomBundle)> connect(
    Channel channel, {
    required String name,
    required String avatar,
    required String token,
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final welcome = Completer<Map<String, dynamic>>();
    ChannelTransport? transport;
    channel.messages.listen(
      (raw) {
        final msg = jsonDecode(raw) as Map<String, dynamic>;
        if (!welcome.isCompleted) {
          welcome.complete(msg);
        } else {
          transport?._onMessage(msg);
        }
      },
      onError: (_) {},
      onDone: () {
        if (!welcome.isCompleted) {
          welcome.completeError(ApiException(0, 'network'));
        }
        transport?._onDone();
      },
    );
    channel.send(
      jsonEncode({
        'type': 'hello',
        'name': name,
        'avatar': avatar,
        'token': token,
      }),
    );
    final Map<String, dynamic> w;
    try {
      w = await welcome.future.timeout(timeout);
    } catch (_) {
      await channel.close();
      rethrow;
    }
    if (w['type'] != 'welcome') {
      await channel.close();
      throw ApiException(409, w['error'] as String? ?? 'refused');
    }
    transport = ChannelTransport._(channel, w['id'] as int);
    return (transport, RoomBundle.fromJson(w));
  }

  void _onMessage(Map<String, dynamic> msg) {
    if (_events.isClosed) return; // closed: a late message from the host
    switch (msg['type']) {
      case 'event':
        _events.add(
          TransportEvent(
            msg['name'] as String,
            (msg['data'] as Map).cast<String, dynamic>(),
          ),
        );
      case 'res':
        _pending.remove(msg['id'])?.complete(msg);
    }
  }

  void _onDone() {
    _connected = false;
    if (!_connection.isClosed) _connection.add(false);
    for (final c in _pending.values) {
      c.completeError(ApiException(0, 'network'));
    }
    _pending.clear();
  }

  @override
  bool get isOnline => false;
  @override
  Stream<TransportEvent> get events => _events.stream;
  @override
  Stream<bool> get connection => _connection.stream;
  @override
  bool get isConnected => _connected;

  @override
  Future<Map<String, dynamic>?> send(
    String action, [
    Map<String, dynamic> body = const {},
  ]) async {
    if (!_connected) throw ApiException(0, 'network');
    final id = _nextId++;
    final c = _pending[id] = Completer<Map<String, dynamic>>();
    _channel.send(
      jsonEncode({'type': 'req', 'id': id, 'action': action, 'body': body}),
    );
    final res = await c.future.timeout(const Duration(seconds: 12));
    if (res['error'] != null) {
      throw ApiException(res['status'] as int? ?? 400, res['error'] as String);
    }
    return res;
  }

  @override
  Future<RoomBundle> fetch() async => RoomBundle.fromJson(await send('fetch'));

  @override
  void dispose() {
    _channel.close();
    _events.close();
    _connection.close();
  }
}
