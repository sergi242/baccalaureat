import 'dart:async';
import 'dart:typed_data';

import 'package:nearby_connections/nearby_connections.dart';
import 'package:permission_handler/permission_handler.dart';

import 'channel.dart';

/// Android phone to Android phone, without a network: Google Nearby
/// Connections (Bluetooth to find each other, then Wi-Fi Direct or Bluetooth
/// to talk). Needs Google Play services.
const _serviceId = 'com.petitbac.duel';

/// ConnectionsClient.MAX_BYTES_DATA_SIZE.
const _maxFrame = 32 * 1024;

/// Asks what Nearby needs: location (Android <= 12), the three Bluetooth
/// permissions (12+) and nearby Wi-Fi devices (13+). Permissions that do not
/// exist on this Android version count as granted.
Future<bool> ensureNearbyPermissions() async {
  final result = await [
    Permission.location,
    Permission.bluetoothScan,
    Permission.bluetoothAdvertise,
    Permission.bluetoothConnect,
    Permission.nearbyWifiDevices,
  ].request();
  return result.values.every((s) => s.isGranted || s.isLimited);
}

class _EndpointChannel implements Channel {
  _EndpointChannel(this.endpointId);

  final String endpointId;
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
      Nearby().sendBytesPayload(endpointId, frame);
    }
  }

  @override
  Future<void> close() async {
    _open.remove(endpointId);
    try {
      await Nearby().disconnectFromEndpoint(endpointId);
    } catch (_) {}
    onGone();
  }

  @override
  Future<void> get done => _done.future;
}

/// Nearby is a singleton with ONE set of callbacks, so every payload is
/// routed by endpoint id here.
final Map<String, _EndpointChannel> _open = {};

void _onPayload(String id, Payload payload) {
  final bytes = payload.bytes;
  if (payload.type == PayloadType.BYTES && bytes != null) {
    _open[id]?.onBytes(bytes);
  }
}

void _onGone(String id) => _open.remove(id)?.onGone();

class NearbyHostListener implements HostListener {
  final _channels = StreamController<Channel>.broadcast();

  @override
  NearbyTech get tech => NearbyTech.bluetooth;

  @override
  Stream<Channel> get channels => _channels.stream;

  @override
  Future<void> start(RoomAdvert advert) async {
    // Starting twice throws "already advertising": always stop first.
    try {
      await Nearby().stopAdvertising();
    } catch (_) {}
    final ok = await Nearby().startAdvertising(
      advert.toCompact(),
      // The host is the hub of a star: one referee, many guests.
      Strategy.P2P_STAR,
      serviceId: _serviceId,
      onConnectionInitiated: (id, info) {
        Nearby().acceptConnection(id, onPayLoadRecieved: _onPayload);
      },
      onConnectionResult: (id, status) {
        if (status == Status.CONNECTED) {
          final channel = _open[id] = _EndpointChannel(id);
          _channels.add(channel);
        }
      },
      onDisconnected: _onGone,
    );
    if (!ok) throw StateError('nearby_advertising_failed');
  }

  @override
  Future<void> update(RoomAdvert advert) => start(advert); // keeps guests

  @override
  Future<void> stop() async {
    await Nearby().stopAdvertising();
    await Nearby().stopAllEndpoints();
    for (final channel in _open.values.toList()) {
      channel.onGone();
    }
    _open.clear();
    await _channels.close();
  }
}

class NearbyDiscovery implements Discovery {
  NearbyDiscovery(this.myName);

  final String myName;
  final Map<String, DiscoveredRoom> _rooms = {};
  final _out = StreamController<List<DiscoveredRoom>>.broadcast();

  @override
  NearbyTech get tech => NearbyTech.bluetooth;

  @override
  Stream<List<DiscoveredRoom>> get rooms => _out.stream;

  @override
  Future<void> start() async {
    try {
      await Nearby().stopDiscovery();
    } catch (_) {}
    final ok = await Nearby().startDiscovery(
      myName,
      Strategy.P2P_STAR,
      serviceId: _serviceId,
      onEndpointFound: (id, name, serviceId) {
        final advert = RoomAdvert.fromCompact(name);
        if (advert == null) return;
        _rooms[id] = DiscoveredRoom(advert, {
          NearbyTech.bluetooth: () => _connect(id),
        }, DateTime.now());
        _out.add(_rooms.values.toList());
      },
      onEndpointLost: (id) {
        _rooms.remove(id);
        _out.add(_rooms.values.toList());
      },
    );
    if (!ok) throw StateError('nearby_discovery_failed');
  }

  Future<Channel> _connect(String endpointId) {
    final done = Completer<Channel>();
    // A failure (unknown or already connected endpoint) comes back as a
    // PlatformException: report it at once instead of waiting for the timeout.
    Nearby()
        .requestConnection(
          myName,
          endpointId,
          onConnectionInitiated: (id, info) {
            Nearby().acceptConnection(id, onPayLoadRecieved: _onPayload);
          },
          onConnectionResult: (id, status) {
            if (status == Status.CONNECTED) {
              if (done.isCompleted) {
                // Too late (the caller gave up): do not keep a ghost guest.
                Nearby().disconnectFromEndpoint(id);
                return;
              }
              Nearby().stopDiscovery(); // one radio job at a time
              done.complete(_open[id] = _EndpointChannel(id));
            } else if (!done.isCompleted) {
              done.completeError(StateError('nearby_$status'));
            }
          },
          onDisconnected: _onGone,
        )
        .catchError((Object e) {
          if (!done.isCompleted) done.completeError(e);
          return false;
        });
    return done.future.timeout(
      const Duration(seconds: 20),
      onTimeout: () {
        // The plugin can swallow an unknown result code: give up cleanly.
        Nearby().disconnectFromEndpoint(endpointId);
        throw TimeoutException('nearby connect');
      },
    );
  }

  @override
  Future<void> stop() async {
    try {
      await Nearby().stopDiscovery();
    } catch (_) {}
    await _out.close();
  }
}
