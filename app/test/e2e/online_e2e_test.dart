// Plays a real online game between two app clients against a running
// backend (API + Reverb + queue worker):
//
//   E2E_API_URL=http://127.0.0.1:8000 flutter test test/e2e
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:petit_bac/online/online_session.dart';
import 'package:petit_bac/online/room_controller.dart';
import 'package:petit_bac/online/transport.dart';
import 'package:petit_bac/state/profile_controller.dart';
import 'package:petit_bac/state/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_helpers.dart';

final _url = Platform.environment['E2E_API_URL'];

Future<void> until(
  String what,
  bool Function() condition, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final end = DateTime.now().add(timeout);
  while (!condition()) {
    if (DateTime.now().isAfter(end)) fail('timeout waiting for: $what');
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}

Future<OnlineSession> player(String name, String country) async {
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsController(prefs)
    ..update((s) => s.serverUrl = _url!);
  final profile = ProfileController(prefs)..setIdentity(pseudo: name);
  final session = OnlineSession(prefs, settings, profile, namespace: name);
  await session.connect(language: 'fr', country: country);
  expect(session.status, OnlineStatus.ready, reason: session.error);
  await until('$name socket', () => session.realtime!.isConnected);
  return session;
}

void main() {
  test(
    'two players: lobby, chat, invitation, round, STOP, contest vote, results',
    () async {
      SharedPreferences.setMockInitialValues({});
      final dict = loadTestDictionary('fr');
      final a = await player('Alice', 'FR');
      final b = await player('Bruno', 'BE');

      // Lobby
      final bundleA = await a.createRoom({
        'language': 'fr',
        'category_ids': ['animal', 'country', 'city'],
        'custom_categories': ['Truc'],
        'rounds': 1,
        'round_seconds': 30,
      });
      final code = bundleA.room.code;
      final ra = RoomController(OnlineTransport(a, code), bundleA);
      // Join first: the channel only accepts room members.
      final bundleB = await b.joinRoom(code.toLowerCase());
      final rb = RoomController(OnlineTransport(b, code), bundleB);
      await until(
        'Alice sees Bruno join (realtime)',
        () => ra.state.activePlayers.length == 2,
      );

      // Chat through the socket
      await rb.send('Salut !');
      await until(
        'chat received',
        () => ra.messages.any((m) => m.body == 'Salut !'),
      );

      // Friends + invitation on the private channel
      final invitation = b.invitations.first;
      await a.addFriend(b.me!.friendCode);
      await b.acceptFriend(a.me!.id);
      await a.invite(code, b.me!.id);
      expect((await invitation.timeout(const Duration(seconds: 5))).code, code);

      // Round: letter draw, then typing
      expect(await ra.start(), isTrue);
      await until('Bruno gets round.started', () => rb.state.round != null);
      await until('typing time', () => ra.phase == OnlinePhase.playing);
      final letter = ra.state.round!.letter;
      for (final c in ['animal', 'country', 'city']) {
        ra.setAnswer(c, dict.wordsFor(c, letter).first);
      }
      ra.setAnswer('custom:Truc', '${letter}ouflaboum');
      rb.setAnswer('animal', dict.wordsFor('animal', letter).first);
      expect(await ra.stop(), isTrue, reason: ra.lastError);

      // Bruno's client sends its answers by itself, round gets scored.
      await until(
        'round scored for both',
        () => ra.phase == OnlinePhase.review && rb.phase == OnlinePhase.review,
      );
      final mine = ra.state.results![a.me!.id]!;
      expect(mine['animal']!.status, 'shared');
      expect(mine['country']!.status, 'unique');
      expect(mine['custom:Truc']!.status, 'unknown');
      final before = ra.state.player(a.me!.id)!.score;

      // Contest + vote
      final id = mine['custom:Truc']!.id;
      expect(await ra.contest(id), isTrue);
      await until(
        'Bruno sees the contest',
        () => rb.state.results![a.me!.id]!['custom:Truc']!.contest == 'open',
      );
      expect(await rb.vote(id, true), isTrue);
      await until(
        'Alice sees it accepted',
        () =>
            ra.state.results![a.me!.id]!['custom:Truc']!.contest == 'accepted',
      );
      expect(ra.state.player(a.me!.id)!.score, before + 10);

      // Final results pushed to both
      expect(await ra.next(), isTrue);
      await until(
        'game finished for both',
        () =>
            ra.phase == OnlinePhase.finished &&
            rb.phase == OnlinePhase.finished,
      );
      expect(rb.state.ranking!.first.userId, a.me!.id);

      final board = await b.leaderboard('global', 'season');
      expect((board['entries'] as List).length, greaterThanOrEqualTo(2));
      final country = await a.leaderboard('country', 'season');
      // Only French players, Alice among them (the database may hold others).
      final entries = (country['entries'] as List).cast<Map<String, dynamic>>();
      expect(entries.every((e) => e['user']['country'] == 'FR'), isTrue);
      expect(entries.any((e) => e['user']['id'] == a.me!.id), isTrue);

      ra.dispose();
      rb.dispose();
      a.dispose();
      b.dispose();
    },
    skip: _url == null ? 'set E2E_API_URL to run against a backend' : false,
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
