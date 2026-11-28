/// Transport-independent pieces of nearby play (pure Dart, also on the web):
/// a duplex text pipe, room adverts, message chunking and the merge of
/// rooms found over several technologies.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

/// How a room is reached.
enum NearbyTech {
  /// Same Wi-Fi network or a phone's hotspot: iOS and Android together.
  wifi,

  /// Phone to phone without a network: Google Nearby Connections between
  /// Android phones, Apple Multipeer Connectivity between iPhones.
  bluetooth,
}

extension NearbyTechLabel on NearbyTech {
  /// Brand names: the same in every language.
  String get label => this == NearbyTech.wifi ? 'Wi-Fi' : 'Bluetooth';
}

/// One reliable, ordered, duplex text pipe to a peer: a WebSocket, a Nearby
/// Connections endpoint, a Multipeer peer, or an in-memory pair in tests.
abstract class Channel {
  /// Single-subscription; completes when the peer disconnects.
  Stream<String> get messages;
  void send(String message);
  Future<void> close();

  /// Completes when the channel is closed from either side.
  Future<void> get done;
}

/// What a room announces to the phones around it.
class RoomAdvert {
  const RoomAdvert({
    required this.id,
    required this.name,
    required this.avatar,
    required this.players,
    required this.max,
    required this.status,
    required this.lang,
  });

  /// Random id of the hosting session: the same on every technology, so one
  /// room found twice is shown once.
  final String id;
  final String name;
  final String avatar;
  final int players;
  final int max;

  /// waiting | playing | finished
  final String status;
  final String lang;

  bool get open => status == 'waiting' && players < max;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'avatar': avatar,
    'players': players,
    'max': max,
    'status': status,
    'lang': lang,
  };

  static RoomAdvert? fromJson(Map<String, dynamic> j) {
    try {
      return RoomAdvert(
        id: j['id'] as String,
        name: j['name'] as String,
        avatar: j['avatar'] as String,
        players: j['players'] as int,
        max: j['max'] as int,
        status: j['status'] as String,
        lang: j['lang'] as String,
      );
    } catch (_) {
      return null;
    }
  }

  /// Compact form for Nearby `endpointName` and Multipeer discovery info.
  /// Fits 63 bytes for the usual names: `id|players|max|w|fr|p01|name`.
  String toCompact() {
    final shortName = _truncateUtf8(name, 20);
    return '${id.substring(0, id.length < 8 ? id.length : 8)}|$players|$max|'
        '${status.isEmpty ? 'w' : status[0]}|$lang|$avatar|$shortName';
  }

  static RoomAdvert? fromCompact(String s) {
    final p = s.split('|');
    if (p.length < 7) return null;
    return RoomAdvert(
      id: p[0],
      players: int.tryParse(p[1]) ?? 0,
      max: int.tryParse(p[2]) ?? 0,
      status: switch (p[3]) {
        'w' => 'waiting',
        'f' => 'finished',
        _ => 'playing',
      },
      lang: p[4],
      avatar: p[5],
      name: p.sublist(6).join('|'),
    );
  }
}

String _truncateUtf8(String s, int maxBytes) {
  final out = StringBuffer();
  var bytes = 0;
  for (final rune in s.runes) {
    final ch = String.fromCharCode(rune);
    final n = utf8.encode(ch).length;
    if (bytes + n > maxBytes) break;
    out.write(ch);
    bytes += n;
  }
  return out.toString();
}

/// Host side of one technology: hands out a [Channel] per accepted guest.
abstract class HostListener {
  NearbyTech get tech;
  Stream<Channel> get channels;

  /// Starts accepting guests and announcing the room.
  Future<void> start(RoomAdvert advert);

  /// The advert changed (a player joined...). May restart advertising, which
  /// must not drop the guests already connected.
  Future<void> update(RoomAdvert advert);
  Future<void> stop();
}

/// A room found on the radar, with one way in per technology it was seen on.
class DiscoveredRoom {
  DiscoveredRoom(this.advert, this.routes, this.seen);

  final RoomAdvert advert;
  final Map<NearbyTech, Future<Channel> Function()> routes;
  final DateTime seen;

  Set<NearbyTech> get techs => routes.keys.toSet();

  /// Connects over Wi-Fi first (faster, bigger messages), then Bluetooth.
  Future<Channel> connect() async {
    Object? last;
    for (final tech in NearbyTech.values) {
      final route = routes[tech];
      if (route == null) continue;
      try {
        return await route();
      } catch (e) {
        last = e;
      }
    }
    throw last ?? StateError('no route');
  }
}

abstract class Discovery {
  NearbyTech get tech;
  Stream<List<DiscoveredRoom>> get rooms;
  Future<void> start();
  Future<void> stop();
}

/// Combines several discoveries: one entry per room id, with every route.
class MergedDiscovery {
  MergedDiscovery(this.sources);

  final List<Discovery> sources;
  final _controller = StreamController<List<DiscoveredRoom>>.broadcast();
  final Map<Discovery, List<DiscoveredRoom>> _latest = {};
  final List<StreamSubscription<List<DiscoveredRoom>>> _subs = [];

  /// Technologies that failed to start (permission refused, no Bluetooth...).
  final Map<NearbyTech, Object> failures = {};

  Stream<List<DiscoveredRoom>> get rooms => _controller.stream;

  List<DiscoveredRoom> get current {
    final byId = <String, DiscoveredRoom>{};
    for (final list in _latest.values) {
      for (final room in list) {
        final known = byId[room.advert.id];
        if (known == null) {
          byId[room.advert.id] = room;
        } else {
          byId[room.advert.id] = DiscoveredRoom(
            room.seen.isAfter(known.seen) ? room.advert : known.advert,
            {...known.routes, ...room.routes},
            room.seen.isAfter(known.seen) ? room.seen : known.seen,
          );
        }
      }
    }
    return byId.values.toList();
  }

  Future<void> start() async {
    for (final source in sources) {
      try {
        await source.start();
        _subs.add(
          source.rooms.listen((list) {
            _latest[source] = list;
            if (!_controller.isClosed) _controller.add(current);
          }),
        );
      } catch (e) {
        failures[source.tech] = e;
      }
    }
  }

  Future<void> stop() async {
    for (final s in _subs) {
      await s.cancel();
    }
    for (final source in sources) {
      try {
        await source.stop();
      } catch (_) {}
    }
    await _controller.close();
  }
}

/// Splits messages into frames of at most `maxFrame` bytes, for links with a
/// small payload limit (Nearby Connections: 32 KB). Every frame starts with
/// the header `<messageId>:<index>/<count>|`. Frames of one message may
/// arrive in any order and interleave with other messages.
class Chunker {
  Chunker(this.maxFrame);

  final int maxFrame;
  int _next = 0;
  final Map<int, List<Uint8List?>> _partial = {};

  static const _headerRoom = 24;

  List<Uint8List> split(String message) {
    final body = utf8.encode(message);
    final id = _next++;
    final size = maxFrame - _headerRoom;
    final count = (body.length / size).ceil().clamp(1, 1 << 20);
    return [
      for (var i = 0; i < count; i++)
        Uint8List.fromList([
          ...ascii.encode('$id:$i/$count|'),
          ...body.sublist(i * size, ((i + 1) * size).clamp(0, body.length)),
        ]),
    ];
  }

  /// Feeds a received frame. Returns the full message when its last frame
  /// arrives, null otherwise (and for malformed frames).
  String? add(Uint8List frame) {
    try {
      final bar = frame.indexOf(0x7C);
      if (bar <= 0) return null;
      final h = ascii.decode(frame.sublist(0, bar)).split(RegExp('[:/]'));
      final id = int.parse(h[0]);
      final i = int.parse(h[1]);
      final n = int.parse(h[2]);
      if (n < 1 || n > (1 << 20) || i < 0 || i >= n) return null;
      final parts = _partial.putIfAbsent(id, () => List.filled(n, null));
      if (parts.length != n) return null;
      parts[i] = frame.sublist(bar + 1);
      if (parts.any((p) => p == null)) return null;
      _partial.remove(id);
      return utf8.decode([for (final p in parts) ...p!]);
    } catch (_) {
      return null;
    }
  }

  /// Drops the half-received messages (the link closed in the middle).
  void clear() => _partial.clear();
}

/// A connected in-memory pair: tests, and the host phone's own player.
(Channel, Channel) memoryChannelPair() {
  final a = _MemChannel();
  final b = _MemChannel();
  a._peer = b;
  b._peer = a;
  return (a, b);
}

class _MemChannel implements Channel {
  late _MemChannel _peer;
  final _in = StreamController<String>();
  final _done = Completer<void>();

  @override
  Stream<String> get messages => _in.stream;

  @override
  void send(String message) {
    // Delivered asynchronously, like a real link.
    scheduleMicrotask(() {
      if (!_peer._in.isClosed) _peer._in.add(message);
    });
  }

  @override
  Future<void> close() async {
    _shut();
    _peer._shut();
  }

  void _shut() {
    if (!_done.isCompleted) {
      _done.complete();
      _in.close();
    }
  }

  @override
  Future<void> get done => _done.future;
}
