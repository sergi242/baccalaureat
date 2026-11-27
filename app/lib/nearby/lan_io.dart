import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../online/api.dart' show ApiException;
import '../online/models.dart';
import '../online/transport.dart';
import 'local_engine.dart';
import 'nearby_room.dart';

const lanSupported = true;

String _randomId() {
  final r = Random.secure();
  return List.generate(12, (_) => r.nextInt(36).toRadixString(36)).join();
}

/// IPv4 addresses of this phone on the local network (Wi-Fi, hotspot).
Future<List<String>> localAddresses() async {
  final interfaces = await NetworkInterface.list(
    type: InternetAddressType.IPv4,
  );
  return [
    for (final i in interfaces)
      for (final a in i.addresses)
        if (!a.isLoopback) a.address,
  ];
}

/// Hosts a nearby game: WebSocket server + UDP announcements so phones on
/// the same Wi-Fi (or connected to this phone's hotspot) can find it.
class LanHost {
  LanHost(
    this.engine, {
    required this.name,
    required this.avatar,
    this.extraBeaconTargets = const [],
  });

  final LocalRoomEngine engine;
  final String name;
  final String avatar;

  /// Extra addresses to announce to (tests use loopback).
  final List<InternetAddress> extraBeaconTargets;

  final String id = _randomId();
  HttpServer? _server;
  RawDatagramSocket? _udp;
  Timer? _beacon;
  final Map<WebSocket, int> _clients = {};

  int get port => _server!.port;

  Future<void> start({int port = nearbyPort}) async {
    try {
      _server = await HttpServer.bind(InternetAddress.anyIPv4, port);
    } on SocketException {
      _server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    }
    _server!.listen(_onRequest);
    engine.onEvent = _broadcast;
    _udp = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0)
      ..broadcastEnabled = true;
    _announce();
    _beacon = Timer.periodic(const Duration(seconds: 1), (_) => _announce());
  }

  Future<void> _announce() async {
    final snap = engine.snapshot();
    final data = utf8.encode(
      jsonEncode({
        'app': 'petitbac',
        'v': 1,
        'id': id,
        'name': name,
        'avatar': avatar,
        'port': port,
        'players': (snap['players'] as List)
            .where((p) => p['active'] == true)
            .length,
        'max': engine.settings['max_players'],
        'status': engine.status,
        'lang': engine.dictionary.language,
      }),
    );
    final targets = <InternetAddress>{
      InternetAddress('255.255.255.255'),
      ...extraBeaconTargets,
    };
    // Subnet broadcast (x.y.z.255) works better than the global one on
    // many routers and hotspots.
    for (final a in await localAddresses()) {
      final parts = a.split('.');
      targets.add(InternetAddress('${parts[0]}.${parts[1]}.${parts[2]}.255'));
    }
    for (final t in targets) {
      try {
        _udp?.send(data, t, nearbyDiscoveryPort);
      } catch (_) {}
    }
  }

  Future<void> _onRequest(HttpRequest request) async {
    if (!WebSocketTransformer.isUpgradeRequest(request)) {
      request.response
        ..statusCode = HttpStatus.ok
        ..write('petitbac')
        ..close();
      return;
    }
    final socket = await WebSocketTransformer.upgrade(request);
    socket.listen(
      (raw) => _onMessage(socket, raw),
      onDone: () {
        final id = _clients.remove(socket);
        if (id != null) _guard(() => engine.leave(id));
      },
    );
  }

  void _send(WebSocket s, Map<String, dynamic> msg) {
    try {
      s.add(jsonEncode(msg));
    } catch (_) {}
  }

  void _broadcast(String name, Map<String, dynamic> data) {
    for (final s in _clients.keys.toList()) {
      _send(s, {'type': 'event', 'name': name, 'data': data});
    }
  }

  void _guard(void Function() f) {
    try {
      f();
    } catch (_) {}
  }

  void _onMessage(WebSocket socket, dynamic raw) {
    final msg = jsonDecode(raw as String) as Map<String, dynamic>;
    if (msg['type'] == 'hello') {
      try {
        final id = engine.join(
          msg['name'] as String,
          msg['avatar'] as String,
          msg['token'] as String,
        );
        _clients[socket] = id;
        _send(socket, {
          'type': 'welcome',
          'id': id,
          'room': engine.snapshot(),
          'messages': engine.messages,
        });
      } on ApiException catch (e) {
        _send(socket, {'type': 'refused', 'error': e.code});
        socket.close();
      }
      return;
    }
    final me = _clients[socket];
    if (msg['type'] != 'req' || me == null) return;
    final body = (msg['body'] as Map?)?.cast<String, dynamic>() ?? {};
    Map<String, dynamic>? extra;
    try {
      switch (msg['action']) {
        case 'start':
          engine.start(me);
        case 'stop':
          engine.stop(me, (body['answers'] as Map).cast<String, dynamic>());
        case 'answers':
          engine.submit(me, (body['answers'] as Map).cast<String, dynamic>());
        case 'next':
          engine.next(me);
        case 'settings':
          engine.updateSettings(me, body);
        case 'contest':
          engine.contest(me, body['id'] as int);
        case 'vote':
          engine.vote(me, body['id'] as int, body['accept'] as bool);
        case 'message':
          extra = {'message': engine.message(me, body['body'] as String)};
        case 'leave':
          _clients.remove(socket);
          engine.leave(me);
        case 'fetch':
          break;
      }
      _send(socket, {
        'type': 'res',
        'id': msg['id'],
        'ok': true,
        'room': engine.snapshot(),
        'messages': engine.messages,
        ...?extra,
      });
    } on ApiException catch (e) {
      _send(socket, {
        'type': 'res',
        'id': msg['id'],
        'error': e.code,
        'status': e.status,
      });
    }
  }

  Future<void> stop() async {
    _beacon?.cancel();
    _udp?.close();
    for (final s in _clients.keys.toList()) {
      await s.close();
    }
    _clients.clear();
    await _server?.close(force: true);
    engine.dispose();
  }
}

/// Listens to UDP announcements of nearby games.
class LanDiscovery {
  RawDatagramSocket? _socket;
  Timer? _expiry;
  final Map<String, NearbyRoom> _rooms = {};
  final _controller = StreamController<List<NearbyRoom>>.broadcast();

  Stream<List<NearbyRoom>> get rooms => _controller.stream;
  List<NearbyRoom> get current => _rooms.values.toList();

  Future<void> start() async {
    _socket = await RawDatagramSocket.bind(
      InternetAddress.anyIPv4,
      nearbyDiscoveryPort,
      reuseAddress: true,
    );
    _socket!.listen((event) {
      if (event != RawSocketEvent.read) return;
      final d = _socket!.receive();
      if (d == null) return;
      try {
        final j = jsonDecode(utf8.decode(d.data)) as Map<String, dynamic>;
        if (j['app'] != 'petitbac') return;
        _rooms[j['id'] as String] = NearbyRoom(
          id: j['id'] as String,
          host: d.address.address,
          port: j['port'] as int,
          name: j['name'] as String,
          avatar: j['avatar'] as String,
          players: j['players'] as int,
          maxPlayers: j['max'] as int,
          status: j['status'] as String,
          language: j['lang'] as String,
          seen: DateTime.now(),
        );
        _controller.add(current);
      } catch (_) {}
    });
    _expiry = Timer.periodic(const Duration(seconds: 1), (_) {
      final before = _rooms.length;
      _rooms.removeWhere(
        (_, r) =>
            DateTime.now().difference(r.seen) > const Duration(seconds: 4),
      );
      if (_rooms.length != before) _controller.add(current);
    });
  }

  void stop() {
    _expiry?.cancel();
    _socket?.close();
    _controller.close();
  }
}

/// Client side of a nearby game (the host phone uses it too, on loopback).
class LanTransport implements RoomTransport {
  LanTransport._(this._socket, this.myId);

  final WebSocket _socket;
  @override
  final int myId;
  final _events = StreamController<TransportEvent>.broadcast();
  final _connection = StreamController<bool>.broadcast();
  final Map<int, Completer<Map<String, dynamic>>> _pending = {};
  int _nextId = 1;
  bool _connected = true;

  /// Connects and introduces the player. Returns the transport and the
  /// first snapshot.
  static Future<(LanTransport, RoomBundle)> connect({
    required String host,
    required int port,
    required String name,
    required String avatar,
    required String token,
  }) async {
    final socket = await WebSocket.connect('ws://$host:$port')
        .timeout(const Duration(seconds: 6));
    final welcome = Completer<Map<String, dynamic>>();
    LanTransport? transport;
    socket.listen(
      (raw) {
        final msg = jsonDecode(raw as String) as Map<String, dynamic>;
        if (!welcome.isCompleted) {
          welcome.complete(msg);
        } else {
          transport?._onMessage(msg);
        }
      },
      onDone: () {
        if (!welcome.isCompleted) {
          welcome.completeError(ApiException(0, 'network'));
        }
        transport?._onDone();
      },
    );
    socket.add(
      jsonEncode({
        'type': 'hello',
        'name': name,
        'avatar': avatar,
        'token': token,
      }),
    );
    final w = await welcome.future.timeout(const Duration(seconds: 6));
    if (w['type'] != 'welcome') {
      throw ApiException(409, w['error'] as String? ?? 'refused');
    }
    transport = LanTransport._(socket, w['id'] as int);
    return (transport, RoomBundle.fromJson(w));
  }

  void _onMessage(Map<String, dynamic> msg) {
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
    _socket.add(
      jsonEncode({'type': 'req', 'id': id, 'action': action, 'body': body}),
    );
    final res = await c.future.timeout(const Duration(seconds: 8));
    if (res['error'] != null) {
      throw ApiException(res['status'] as int? ?? 400, res['error'] as String);
    }
    return res;
  }

  @override
  Future<RoomBundle> fetch() async => RoomBundle.fromJson(await send('fetch'));

  @override
  void dispose() {
    _socket.close();
    _events.close();
    _connection.close();
  }
}

String newPlayerToken() => _randomId();
