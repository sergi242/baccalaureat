import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

/// An event received on a channel.
class RealtimeEvent {
  RealtimeEvent(this.channel, this.name, this.data);

  final String channel;
  final String name;
  final Map<String, dynamic> data;
}

typedef ChannelAuthorizer = Future<Map<String, dynamic>> Function(
  String socketId,
  String channel,
);

/// Minimal client of the Pusher protocol spoken by Laravel Reverb:
/// connect, authorize private/presence channels, receive events,
/// ping, and reconnect with backoff.
class RealtimeClient {
  RealtimeClient({
    required this.url,
    required this.authorize,
    WebSocketChannel Function(Uri)? connect,
  }) : _connect = connect ?? WebSocketChannel.connect;

  /// `ws(s)://host:port/app/<key>?protocol=7`
  final Uri url;
  final ChannelAuthorizer authorize;
  final WebSocketChannel Function(Uri) _connect;

  final _events = StreamController<RealtimeEvent>.broadcast();
  final _connected = StreamController<bool>.broadcast();
  final Set<String> _channels = {};
  final Map<String, int> _authRetries = {};
  WebSocketChannel? _socket;
  StreamSubscription<dynamic>? _sub;
  String? _socketId;
  Timer? _ping;
  Timer? _retry;
  int _attempt = 0;
  bool _closed = false;

  Stream<RealtimeEvent> get events => _events.stream;
  Stream<bool> get connection => _connected.stream;
  bool get isConnected => _socketId != null;

  static Uri buildUrl({
    required String scheme,
    required String host,
    required int port,
    required String key,
  }) => Uri(
    scheme: scheme == 'https' ? 'wss' : 'ws',
    host: host,
    port: port,
    path: '/app/$key',
    queryParameters: {'protocol': '7', 'client': 'petitbac', 'version': '1.0'},
  );

  void open() {
    _closed = false;
    _socket = _connect(url);
    _sub = _socket!.stream.listen(
      _onMessage,
      onDone: _onDisconnect,
      onError: (_) => _onDisconnect(),
    );
  }

  void _onMessage(dynamic raw) {
    final msg = jsonDecode(raw as String) as Map<String, dynamic>;
    final event = msg['event'] as String;
    final channel = msg['channel'] as String?;
    final data = msg['data'];
    final decoded = data is String && data.isNotEmpty
        ? jsonDecode(data)
        : (data ?? <String, dynamic>{});
    switch (event) {
      case 'pusher:connection_established':
        _socketId = (decoded as Map)['socket_id'] as String;
        _attempt = 0;
        _connected.add(true);
        _ping?.cancel();
        _ping = Timer.periodic(const Duration(seconds: 30), (_) {
          _send({'event': 'pusher:ping', 'data': {}});
        });
        for (final c in _channels) {
          _subscribe(c);
        }
      case 'pusher:ping':
        _send({'event': 'pusher:pong', 'data': {}});
      case 'pusher:pong' || 'pusher_internal:subscription_succeeded':
        break;
      case 'pusher:error':
        break;
      default:
        if (channel != null && decoded is Map<String, dynamic>) {
          _events.add(RealtimeEvent(channel, event, decoded));
        }
    }
  }

  void _onDisconnect() {
    _socketId = null;
    _ping?.cancel();
    _sub?.cancel();
    if (_closed) return;
    _connected.add(false);
    // 1s, 2s, 4s... up to 30s.
    final delay = Duration(seconds: (1 << _attempt).clamp(1, 30));
    _attempt++;
    _retry = Timer(delay, open);
  }

  void _send(Map<String, dynamic> msg) => _socket?.sink.add(jsonEncode(msg));

  Future<void> _subscribe(String channel) async {
    final id = _socketId;
    if (id == null) return;
    final data = <String, dynamic>{'channel': channel};
    if (channel.startsWith('private-') || channel.startsWith('presence-')) {
      try {
        final auth = await authorize(id, channel);
        data['auth'] = auth['auth'];
        if (auth['channel_data'] != null) {
          data['channel_data'] = auth['channel_data'];
        }
      } catch (_) {
        // Not allowed yet (join still in flight) or left the room: try
        // again a little later while we still want this channel.
        Timer(const Duration(seconds: 2), () {
          if (_channels.contains(channel) && _authRetries[channel]! < 3) {
            _authRetries[channel] = _authRetries[channel]! + 1;
            _subscribe(channel);
          }
        });
        _authRetries.putIfAbsent(channel, () => 0);
        return;
      }
    }
    _send({'event': 'pusher:subscribe', 'data': data});
  }

  void subscribe(String channel) {
    if (_channels.add(channel)) _subscribe(channel);
  }

  void unsubscribe(String channel) {
    if (_channels.remove(channel)) {
      _send({
        'event': 'pusher:unsubscribe',
        'data': {'channel': channel},
      });
    }
  }

  void close() {
    _closed = true;
    _ping?.cancel();
    _retry?.cancel();
    _sub?.cancel();
    _socket?.sink.close();
    _socketId = null;
  }
}
