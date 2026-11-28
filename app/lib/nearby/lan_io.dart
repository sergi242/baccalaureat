import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'channel.dart';
import 'nearby_room.dart';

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

/// A [WebSocket] as a [Channel].
class WsChannel implements Channel {
  WsChannel(this._socket) {
    _socket.done.then(
      (_) {
        if (!_done.isCompleted) _done.complete();
      },
      onError: (_) {
        if (!_done.isCompleted) _done.complete();
      },
    );
  }

  final WebSocket _socket;
  final _done = Completer<void>();

  static Future<WsChannel> connect(String host, int port) async => WsChannel(
    await WebSocket.connect('ws://$host:$port')
        .timeout(const Duration(seconds: 6)),
  );

  @override
  Stream<String> get messages =>
      _socket.where((e) => e is String).cast<String>();

  @override
  void send(String message) => _socket.add(message);

  @override
  Future<void> close() => _socket.close();

  @override
  Future<void> get done => _done.future;
}

/// Wi-Fi host: a WebSocket server plus UDP announcements, so phones on the
/// same network (or on this phone's hotspot) find the room.
class LanHostListener implements HostListener {
  LanHostListener({this.port = nearbyPort, this.extraBeaconTargets = const []});

  final int port;

  /// Extra addresses to announce to (tests use loopback).
  final List<InternetAddress> extraBeaconTargets;

  final _channels = StreamController<Channel>.broadcast();
  HttpServer? _server;
  RawDatagramSocket? _udp;
  Timer? _beacon;
  RoomAdvert? _advert;

  /// The port actually used (another one if [port] was busy).
  int get boundPort => _server!.port;

  @override
  NearbyTech get tech => NearbyTech.wifi;

  @override
  Stream<Channel> get channels => _channels.stream;

  @override
  Future<void> start(RoomAdvert advert) async {
    _advert = advert;
    try {
      _server = await HttpServer.bind(InternetAddress.anyIPv4, port);
    } on SocketException {
      _server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    }
    _server!.listen(_onRequest);
    _udp = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0)
      ..broadcastEnabled = true;
    _announce();
    _beacon = Timer.periodic(const Duration(seconds: 1), (_) => _announce());
  }

  @override
  Future<void> update(RoomAdvert advert) async => _advert = advert;

  Future<void> _announce() async {
    final advert = _advert;
    if (advert == null) return;
    final data = utf8.encode(
      jsonEncode({
        'app': 'petitbac',
        'v': 2,
        ...advert.toJson(),
        'port': boundPort,
      }),
    );
    final targets = <InternetAddress>{
      InternetAddress('255.255.255.255'),
      ...extraBeaconTargets,
    };
    // The subnet broadcast (x.y.z.255) works better than the global one on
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
    _channels.add(WsChannel(await WebSocketTransformer.upgrade(request)));
  }

  @override
  Future<void> stop() async {
    _beacon?.cancel();
    _udp?.close();
    await _server?.close(force: true);
    await _channels.close();
  }
}

/// Listens to the UDP announcements of rooms on the local network.
class LanDiscovery implements Discovery {
  RawDatagramSocket? _socket;
  Timer? _expiry;
  final Map<String, DiscoveredRoom> _rooms = {};
  final _controller = StreamController<List<DiscoveredRoom>>.broadcast();

  @override
  NearbyTech get tech => NearbyTech.wifi;

  @override
  Stream<List<DiscoveredRoom>> get rooms => _controller.stream;

  @override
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
        final advert = RoomAdvert.fromJson(j);
        if (advert == null) return;
        final host = d.address.address;
        final port = j['port'] as int;
        _rooms[advert.id] = DiscoveredRoom(advert, {
          NearbyTech.wifi: () => WsChannel.connect(host, port),
        }, DateTime.now());
        _controller.add(_rooms.values.toList());
      } catch (_) {}
    });
    _expiry = Timer.periodic(const Duration(seconds: 1), (_) {
      final before = _rooms.length;
      _rooms.removeWhere(
        (_, r) =>
            DateTime.now().difference(r.seen) > const Duration(seconds: 4),
      );
      if (_rooms.length != before) _controller.add(_rooms.values.toList());
    });
  }

  @override
  Future<void> stop() async {
    _expiry?.cancel();
    _socket?.close();
    await _controller.close();
  }
}
