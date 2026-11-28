import 'dart:async';

import 'package:flutter/services.dart';
import 'package:petitbac_mpc/petitbac_mpc.dart';

import 'channel.dart';

/// iPhone to iPhone, without a network: Apple Multipeer Connectivity through
/// our own small Swift plugin (packages/petitbac_mpc). The app must stay in
/// the foreground: iOS suspends Multipeer in the background.
const _method = MethodChannel(mpcMethodChannel);
const _events = EventChannel(mpcEventChannel);

/// Multipeer sends are comfortable up to a few tens of KB.
const _maxFrame = 60 * 1024;

class MpcChannel implements Channel {
  MpcChannel(this.peerId);

  final String peerId;
  final _in = StreamController<String>();
  final _done = Completer<void>();
  final _chunks = Chunker(_maxFrame);

  void onBytes(Uint8List bytes) {
    final message = _chunks.add(bytes);
    if (message != null && !_in.isClosed) _in.add(message);
  }

  void onGone() {
    _chunks.clear();
    if (!_done.isCompleted) {
      _done.complete();
      _in.close();
    }
  }

  @override
  Stream<String> get messages => _in.stream;

  @override
  void send(String message) {
    for (final frame in _chunks.split(message)) {
      _method
          .invokeMethod<void>('send', {'peerId': peerId, 'data': frame})
          .catchError((_) => onGone());
    }
  }

  @override
  Future<void> close() async {
    try {
      await _method.invokeMethod<void>('disconnect', {'peerId': peerId});
    } catch (_) {}
    onGone();
  }

  @override
  Future<void> get done => _done.future;
}

/// Routes the native events: one stream for the whole app.
class MpcHub {
  MpcHub._();

  static final MpcHub instance = MpcHub._();

  StreamSubscription<dynamic>? _sub;
  final Map<String, MpcChannel> _channels = {};
  final Map<String, Completer<Channel>> _pending = {};
  final _guests = StreamController<MpcChannel>.broadcast();
  final _found = StreamController<Map<String, dynamic>>.broadcast();

  /// Guests that connected to the room this phone hosts.
  Stream<MpcChannel> get guests => _guests.stream;

  /// found / lost events of the browser.
  Stream<Map<String, dynamic>> get discovered => _found.stream;

  void listen() {
    _sub ??= _events.receiveBroadcastStream().listen(_onEvent);
  }

  void _onEvent(dynamic raw) {
    final e = Map<String, dynamic>.from(raw as Map);
    final peer = e['peerId'] as String?;
    switch (e['type']) {
      case 'found' || 'lost':
        _found.add(e);
      case 'connected':
        final channel = _channels[peer!] = MpcChannel(peer);
        final waiting = _pending.remove(peer);
        if (waiting != null) {
          waiting.complete(channel);
        } else {
          _guests.add(channel);
        }
      case 'data':
        _channels[peer!]?.onBytes(e['data'] as Uint8List);
      case 'disconnected':
        _channels.remove(peer)?.onGone();
        _pending.remove(peer)?.completeError(StateError('mpc_disconnected'));
    }
  }

  /// Invites the hosting phone and waits for the session to connect.
  Future<Channel> connect(String peerId) async {
    final done = _pending[peerId] = Completer<Channel>();
    try {
      await _method.invokeMethod<void>('invite', {'peerId': peerId});
    } catch (e) {
      _pending.remove(peerId);
      rethrow;
    }
    return done.future.timeout(
      const Duration(seconds: 22),
      onTimeout: () {
        _pending.remove(peerId);
        throw TimeoutException('mpc invite');
      },
    );
  }
}

class MpcHostListener implements HostListener {
  StreamSubscription<MpcChannel>? _sub;
  final _channels = StreamController<Channel>.broadcast();

  @override
  NearbyTech get tech => NearbyTech.bluetooth;

  @override
  Stream<Channel> get channels => _channels.stream;

  @override
  Future<void> start(RoomAdvert advert) async {
    final hub = MpcHub.instance..listen();
    _sub ??= hub.guests.listen(_channels.add);
    await _method.invokeMethod<void>('advertise', {'info': advert.toCompact()});
  }

  /// Re-advertising recreates the advertiser only: connected guests stay.
  @override
  Future<void> update(RoomAdvert advert) async {
    await _method.invokeMethod<void>('advertise', {'info': advert.toCompact()});
  }

  @override
  Future<void> stop() async {
    await _sub?.cancel();
    await _method.invokeMethod<void>('stop');
    await _channels.close();
  }
}

class MpcDiscovery implements Discovery {
  final Map<String, DiscoveredRoom> _rooms = {};
  final _out = StreamController<List<DiscoveredRoom>>.broadcast();
  StreamSubscription<Map<String, dynamic>>? _sub;

  @override
  NearbyTech get tech => NearbyTech.bluetooth;

  @override
  Stream<List<DiscoveredRoom>> get rooms => _out.stream;

  @override
  Future<void> start() async {
    final hub = MpcHub.instance..listen();
    _sub = hub.discovered.listen((e) {
      final peer = e['peerId'] as String;
      if (e['type'] == 'lost') {
        _rooms.remove(peer);
      } else {
        final advert = RoomAdvert.fromCompact(e['info'] as String? ?? '');
        if (advert == null) return;
        _rooms[peer] = DiscoveredRoom(advert, {
          NearbyTech.bluetooth: () => hub.connect(peer),
        }, DateTime.now());
      }
      _out.add(_rooms.values.toList());
    });
    await _method.invokeMethod<void>('browse');
  }

  @override
  Future<void> stop() async {
    await _sub?.cancel();
    try {
      await _method.invokeMethod<void>('stopBrowse');
    } catch (_) {}
    await _out.close();
  }
}
