import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:petit_bac/nearby/lan_io.dart';
import 'package:petit_bac/nearby/local_engine.dart';
import 'package:petit_bac/online/room_controller.dart';

import 'test_helpers.dart';

Future<void> until(String what, bool Function() ok, {int seconds = 12}) async {
  final end = DateTime.now().add(Duration(seconds: seconds));
  while (!ok()) {
    if (DateTime.now().isAfter(end)) fail('timeout: $what');
    await Future<void>.delayed(const Duration(milliseconds: 50));
  }
}

void main() {
  test('nearby game: discovery, join, STOP, contest vote, results', () async {
    final dict = loadTestDictionary('fr');
    final engine = LocalRoomEngine(
      dictionary: dict,
      settings: {
        'category_ids': ['animal', 'country', 'city'],
        'custom_categories': ['Truc'],
        'rounds': 1,
        'round_seconds': 30,
      },
    );
    final host = LanHost(
      engine,
      name: 'Sam',
      avatar: 'p01',
      extraBeaconTargets: [InternetAddress.loopbackIPv4],
    );
    final discovery = LanDiscovery();
    await discovery.start();
    await host.start(port: 0);

    // The guest sees the room through the UDP announcement.
    await until('room announced', () => discovery.current.isNotEmpty);
    final found = discovery.current.first;
    expect(found.name, 'Sam');
    expect(found.port, host.port);
    expect(found.open, isTrue);

    // Host plays through loopback like everyone else.
    final (ht, hb) = await LanTransport.connect(
      host: '127.0.0.1',
      port: host.port,
      name: 'Sam',
      avatar: 'p01',
      token: 'host',
    );
    final (gt, gb) = await LanTransport.connect(
      host: '127.0.0.1',
      port: found.port,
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

    // Guest's controller sends its answers automatically.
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
    expect(
      dict.wordsFor('custom:Truc', letter),
      contains('${letter}ouflaboum'),
    );

    expect(await b.next(), isFalse); // host only
    expect(await a.next(), isTrue);
    await until(
      'finished',
      () => a.phase == OnlinePhase.finished && b.phase == OnlinePhase.finished,
    );
    expect(b.state.ranking!.first.userId, a.myId);

    // Late joiners are refused once the game started.
    final late = await LanTransport.connect(
      host: '127.0.0.1',
      port: host.port,
      name: 'X',
      avatar: 'p03',
      token: 'late',
    ).then((_) => 'joined', onError: (Object e) => '$e');
    expect(late, contains('game_already_started'));

    a.dispose();
    b.dispose();
    discovery.stop();
    await host.stop();
  }, timeout: const Timeout(Duration(seconds: 60)));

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
