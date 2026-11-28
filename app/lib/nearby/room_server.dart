import 'dart:async';
import 'dart:convert';
import 'dart:math';

import '../online/api.dart' show ApiException;
import 'channel.dart';
import 'local_engine.dart';

String randomId() {
  final r = Random.secure();
  return List.generate(12, (_) => r.nextInt(36).toRadixString(36)).join();
}

/// Runs a nearby game on the host phone: the referee ([LocalRoomEngine]) plus
/// the protocol spoken with every guest, over any number of technologies
/// (Wi-Fi and Bluetooth at once). Guests, and the host's own player, are
/// plain [Channel]s.
class RoomServer {
  RoomServer(
    this.engine, {
    required this.name,
    required this.avatar,
    String? id,
    this.advertDelay = const Duration(seconds: 2),
  }) : id = id ?? randomId() {
    engine.onEvent = _broadcast;
  }

  final LocalRoomEngine engine;
  final String name;
  final String avatar;
  final String id;

  /// Re-advertising restarts the radio on some technologies: wait a little
  /// after a burst of changes.
  final Duration advertDelay;

  final List<HostListener> _listeners = [];
  final Map<Channel, int> _clients = {};
  Timer? _debounce;
  bool _stopped = false;

  /// Technologies that are advertising this room.
  Set<NearbyTech> get techs => {for (final l in _listeners) l.tech};

  RoomAdvert get advert {
    final players = (engine.snapshot()['players'] as List)
        .where((p) => (p as Map)['active'] == true)
        .length;
    return RoomAdvert(
      id: id,
      name: name,
      avatar: avatar,
      players: players,
      max: engine.settings['max_players'] as int,
      status: engine.status,
      lang: engine.dictionary.language,
    );
  }

  /// Starts a technology. Returns false (and carries on with the others)
  /// when it cannot start: no permission, Bluetooth off, port in use...
  Future<bool> addListener(HostListener listener) async {
    try {
      await listener.start(advert);
    } catch (_) {
      return false;
    }
    _listeners.add(listener);
    listener.channels.listen(attach);
    return true;
  }

  /// Serves one guest.
  void attach(Channel channel) {
    channel.messages.listen((raw) => _onMessage(channel, raw), onError: (_) {});
    channel.done.then((_) {
      final player = _clients.remove(channel);
      if (player != null && !_stopped) _guard(() => engine.leave(player));
    });
  }

  void _guard(void Function() f) {
    try {
      f();
    } catch (_) {}
  }

  void _send(Channel c, Map<String, dynamic> msg) {
    try {
      c.send(jsonEncode(msg));
    } catch (_) {}
  }

  void _broadcast(String name, Map<String, dynamic> data) {
    for (final c in _clients.keys.toList()) {
      _send(c, {'type': 'event', 'name': name, 'data': data});
    }
    _scheduleAdvert();
  }

  void _scheduleAdvert() {
    if (_stopped) return;
    _debounce?.cancel();
    _debounce = Timer(advertDelay, () {
      final a = advert;
      for (final l in _listeners) {
        l.update(a).catchError((_) {});
      }
    });
  }

  void _onMessage(Channel channel, String raw) {
    final Map<String, dynamic> msg;
    try {
      msg = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    if (msg['type'] == 'hello') {
      try {
        final player = engine.join(
          msg['name'] as String,
          msg['avatar'] as String,
          msg['token'] as String,
        );
        _clients[channel] = player;
        _send(channel, {
          'type': 'welcome',
          'id': player,
          'room': engine.snapshot(),
          'messages': engine.messages,
        });
      } on ApiException catch (e) {
        _send(channel, {'type': 'refused', 'error': e.code});
        channel.close();
      }
      return;
    }
    final me = _clients[channel];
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
          _clients.remove(channel);
          engine.leave(me);
        case 'fetch':
          break;
      }
      _send(channel, {
        'type': 'res',
        'id': msg['id'],
        'ok': true,
        'room': engine.snapshot(),
        'messages': engine.messages,
        ...?extra,
      });
    } on ApiException catch (e) {
      _send(channel, {
        'type': 'res',
        'id': msg['id'],
        'error': e.code,
        'status': e.status,
      });
    }
  }

  Future<void> stop() async {
    _stopped = true;
    _debounce?.cancel();
    for (final l in _listeners) {
      try {
        await l.stop();
      } catch (_) {}
    }
    for (final c in _clients.keys.toList()) {
      try {
        await c.close();
      } catch (_) {}
    }
    _clients.clear();
    engine.dispose();
  }
}
