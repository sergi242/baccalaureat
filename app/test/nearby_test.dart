import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:petit_bac/nearby/channel.dart';
import 'package:petit_bac/nearby/channel_transport.dart';
import 'package:petit_bac/nearby/lan_io.dart';
import 'package:petit_bac/nearby/local_engine.dart';
import 'package:petit_bac/nearby/room_server.dart';
import 'package:petit_bac/online/room_controller.dart';

import 'test_helpers.dart';

Future<void> until(String what, bool Function() ok, {int seconds = 12}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (!ok()) {
    if (DateTime.now().isAfter(end)) fail('timeout: $what');
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

LocalRoomEngine _engine({Map<String, dynamic>? settings}) => LocalRoomEngine(
  dictionary: loadTestDictionary('fr'),
  settings:
      settings ??
      {
        'category_ids': ['animal', 'country', 'city'],
        'custom_categories': ['Truc'],
        'rounds': 1,
        'round_seconds': 30,
      },
);

/// Plays a whole nearby game: both players reach the host through [hostSide]
/// / [guestSide] channel factories.
Future<void> playGame({
  required RoomServer server,
  required Future<Channel> Function() hostChannel,
  required Future<Channel> Function() guestChannel,
}) async {
  final dict = loadTestDictionary('fr');
  final (ht, hb) = await ChannelTransport.connect(
    await hostChannel(),
    name: 'Sam',
    avatar: 'p01',
    token: 'host',
  );
  final (gt, gb) = await ChannelTransport.connect(
    await guestChannel(),
    name: 'Léa',
    avatar: 'p02',
    token: 'guest',
  );
  final a = RoomController(ht, hb);
  final b = RoomController(gt, gb);
  expect(a.isHost, isTrue);
  expect(b.isHost, isFalse);
  await until('host sees guest', () => a.state.activePlayers.length == 2);

  await b.send('Salut');
  await until('chat', () => a.messages.any((m) => m.body == 'Salut'));

  expect(await a.start(), isTrue);
  await until('guest got round', () => b.state.round != null);
  await until('typing', () => a.phase == OnlinePhase.playing, seconds: 8);
  final letter = a.state.round!.letter;
  for (final c in ['animal', 'country', 'city']) {
    a.setAnswer(c, dict.wordsFor(c, letter).first);
  }
  a.setAnswer('custom:Truc', '${letter}ouflaboum');
  b.setAnswer('animal', dict.wordsFor('animal', letter).first);
  expect(await a.stop(), isTrue, reason: a.lastError);

  await until(
    'scored',
    () => a.phase == OnlinePhase.review && b.phase == OnlinePhase.review,
  );
  final mine = a.state.results![a.myId]!;
  expect(mine['animal']!.status, 'shared');
  expect(mine['country']!.status, 'unique');
  expect(mine['custom:Truc']!.status, 'unknown');

  final id = mine['custom:Truc']!.id;
  expect(await a.contest(id), isTrue);
  await until(
    'vote open',
    () => b.state.results![a.myId]!['custom:Truc']!.contest == 'open',
  );
  expect(await b.vote(id, true), isTrue);
  await until(
    'accepted',
    () => a.state.results![a.myId]!['custom:Truc']!.contest == 'accepted',
  );

  expect(await b.next(), isFalse); // host only
  expect(await a.next(), isTrue);
  await until(
    'finished',
    () => a.phase == OnlinePhase.finished && b.phase == OnlinePhase.finished,
  );
  expect(b.state.ranking!.first.userId, a.myId);
  a.dispose();
  b.dispose();
}

class _FakeHostListener implements HostListener {
  _FakeHostListener(this.tech);

  @override
  final NearbyTech tech;
  final _out = StreamController<Channel>.broadcast();
  RoomAdvert? advert;
  int updates = 0;
  bool stopped = false;

  /// A guest "connects": returns its side of the channel.
  Channel connectGuest() {
    final (server, guest) = memoryChannelPair();
    _out.add(server);
    return guest;
  }

  @override
  Stream<Channel> get channels => _out.stream;
  @override
  Future<void> start(RoomAdvert a) async => advert = a;
  @override
  Future<void> update(RoomAdvert a) async {
    advert = a;
    updates++;
  }

  @override
  Future<void> stop() async => stopped = true;
}

class _BrokenListener extends _FakeHostListener {
  _BrokenListener() : super(NearbyTech.bluetooth);
  @override
  Future<void> start(RoomAdvert a) async => throw StateError('no permission');
}

void main() {
  test(
    'whole game over in-memory channels (the protocol, no sockets)',
    () async {
      final server = RoomServer(_engine(), name: 'Sam', avatar: 'p01');
      final bluetooth = _FakeHostListener(NearbyTech.bluetooth);
      expect(await server.addListener(bluetooth), isTrue);
      await playGame(
        server: server,
        hostChannel: () async {
          final (s, c) = memoryChannelPair();
          server.attach(s);
          return c;
        },
        guestChannel: () async => bluetooth.connectGuest(),
      );
      await server.stop();
      expect(bluetooth.stopped, isTrue);
    },
    timeout: const Timeout(Duration(seconds: 40)),
  );

  test(
    'whole game over real Wi-Fi sockets: discovery by UDP, WebSocket',
    () async {
      final server = RoomServer(_engine(), name: 'Sam', avatar: 'p01');
      final wifi = LanHostListener(
        port: 0,
        extraBeaconTargets: [InternetAddress.loopbackIPv4],
      );
      final discovery = LanDiscovery();
      await discovery.start();
      expect(await server.addListener(wifi), isTrue);

      final seen = Completer<List<DiscoveredRoom>>();
      discovery.rooms.listen((r) {
        if (r.isNotEmpty && !seen.isCompleted) seen.complete(r);
      });
      final rooms = await seen.future.timeout(const Duration(seconds: 10));
      final room = rooms.first;
      expect(room.advert.name, 'Sam');
      expect(room.advert.id, server.id);
      expect(room.advert.open, isTrue);
      expect(room.techs, {NearbyTech.wifi});

      await playGame(
        server: server,
        hostChannel: () async {
          final (s, c) = memoryChannelPair();
          server.attach(s);
          return c;
        },
        guestChannel: room.connect,
      );

      // Late joiners are refused once the game started.
      final late = await ChannelTransport.connect(
        await room.connect(),
        name: 'X',
        avatar: 'p03',
        token: 'late',
      ).then((_) => 'joined', onError: (Object e) => '$e');
      expect(late, contains('game_already_started'));

      await discovery.stop();
      await server.stop();
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );

  test('a technology that cannot start does not stop the others', () async {
    final server = RoomServer(_engine(), name: 'Sam', avatar: 'p01');
    final wifi = _FakeHostListener(NearbyTech.wifi);
    expect(await server.addListener(_BrokenListener()), isFalse);
    expect(await server.addListener(wifi), isTrue);
    expect(server.techs, {NearbyTech.wifi});
    await server.stop();
  });

  test('every technology re-advertises after a change, debounced', () async {
    final engine = _engine();
    final server = RoomServer(
      engine,
      name: 'Sam',
      avatar: 'p01',
      advertDelay: const Duration(milliseconds: 100),
    );
    final wifi = _FakeHostListener(NearbyTech.wifi);
    final bluetooth = _FakeHostListener(NearbyTech.bluetooth);
    await server.addListener(wifi);
    await server.addListener(bluetooth);
    expect(wifi.advert!.players, 0);

    final (s, c) = memoryChannelPair();
    server.attach(s);
    final (_, bundle) = await ChannelTransport.connect(
      c,
      name: 'Sam',
      avatar: 'p01',
      token: 't1',
    );
    expect(bundle.room.players.length, 1);
    // Several quick changes: one update per technology.
    final (s2, c2) = memoryChannelPair();
    server.attach(s2);
    await ChannelTransport.connect(c2, name: 'Léa', avatar: 'p02', token: 't2');
    await until(
      'advert updated',
      () => wifi.updates > 0 && bluetooth.updates > 0,
    );
    expect(wifi.advert!.players, 2);
    expect(bluetooth.advert!.players, 2);
    expect(wifi.updates, bluetooth.updates);
    await server.stop();
  });

  test('engine: full alphabet and teams', () {
    final engine = LocalRoomEngine(
      dictionary: loadTestDictionary('fr'),
      settings: {
        'full_alphabet': true,
        'category_ids': ['animal', 'city', 'job'],
      },
      mode: 'teams',
    );
    for (final (i, n) in ['A', 'B', 'C', 'D'].indexed) {
      engine.join(n, 'p04', 't$i');
    }
    engine.start(1);
    final snap = engine.snapshot();
    expect(snap['total_rounds'], 26);
    final teams = (snap['players'] as List).map((p) => p['team']).toList();
    expect(teams.where((t) => t == 1).length, 2);
    expect(teams.where((t) => t == 2).length, 2);
    engine.dispose();
  });
}
