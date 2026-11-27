import 'package:flutter_test/flutter_test.dart';
import 'package:petit_bac/online/models.dart';
import 'package:petit_bac/online/tournament_models.dart';
import 'package:petit_bac/push/push_service.dart';

Map<String, dynamic> _player(int id, String name, int seed, {int? out}) => {
  'id': id,
  'name': name,
  'avatar': 'p0${id % 9 + 1}',
  'country': 'FR',
  'level': 1,
  'seed': seed,
  'eliminated_round': out,
};

Map<String, dynamic> _match(
  int id,
  int round,
  int slot, {
  int? p1,
  int? p2,
  int? winner,
  String status = 'pending',
  String? result,
  String? room,
}) => {
  'id': id,
  'round': round,
  'slot': slot,
  'player1_id': p1,
  'player2_id': p2,
  'winner_id': winner,
  'status': status,
  'result': result,
  'room_code': room,
  'ready_until': room == null ? null : 5000,
};

void main() {
  final snapshot = {
    'code': 'ABC234',
    'name': 'Cup',
    'status': 'running',
    'language': 'fr',
    'host_id': 1,
    'max_players': 8,
    'size': 4,
    'rounds': 2,
    'champion_id': null,
    'settings': {
      'category_ids': ['animal', 'country', 'city'],
      'round_seconds': 60,
    },
    'players': [
      _player(1, 'Léa', 1),
      _player(2, 'Tom', 2),
      _player(3, 'Ana', 3, out: 1),
    ],
    'matches': [
      _match(1, 1, 0, p1: 1, winner: 1, status: 'done', result: 'bye'),
      _match(
        2,
        1,
        1,
        p1: 2,
        p2: 3,
        winner: 2,
        status: 'done',
        result: 'forfeit',
        room: 'ROOM22',
      ),
      _match(3, 2, 0, p1: 1, p2: 2, status: 'ready', room: 'FINAL2'),
    ],
    'server_now': 1000,
  };

  test('parses a tournament snapshot and finds my open match', () {
    final t = TournamentState.fromJson(snapshot);
    expect(t.isRunning, isTrue);
    expect(t.rounds, 2);
    expect(t.categoryCount, 3);
    expect(t.matchesOfRound(1).map((m) => m.slot), [0, 1]);
    expect(t.matches.first.isBye, isTrue);
    expect(t.player(3)!.eliminatedRound, 1);
    expect(t.eliminatedRound(1), isNull);
    expect(t.eliminatedRound(3), 1);
    // Finished matches are not "open"; the final is, for both finalists only.
    expect(t.myOpenMatch(1)!.roomCode, 'FINAL2');
    expect(t.myOpenMatch(2)!.id, 3);
    expect(t.myOpenMatch(3), isNull);
  });

  test('room snapshot carries the tournament and sudden death flags', () {
    final room = RoomState.fromJson({
      'code': 'ROOM22',
      'status': 'playing',
      'visibility': 'tournament',
      'mode': 'classic',
      'language': 'fr',
      'host_id': 2,
      'settings': {'round_seconds': 60, 'max_players': 2},
      'categories': <Map<String, dynamic>>[],
      'current_round': 4,
      'total_rounds': 3,
      'players': <Map<String, dynamic>>[],
      'teams': null,
      'round': {
        'number': 4,
        'letter': 'P',
        'status': 'review',
        'starts_at': 1,
        'ends_at': 2,
        'collect_until': null,
        'review_until': 9000,
        'stopped_by': null,
        'submitted': <int>[],
      },
      'results': null,
      'ranking': null,
      'server_now': 5,
      'tournament': {
        'code': 'ABC234',
        'name': 'Cup',
        'round': 1,
        'rounds': 2,
        'match_id': 2,
      },
      'sudden_death': true,
    });
    expect(room.tournament!.name, 'Cup');
    expect(room.suddenDeath, isTrue);
    expect(room.round!.reviewUntil, 9000);
  });

  test('push falls back to a silent no-op without Firebase keys', () async {
    final push = createPushService();
    expect(push, isA<NoopPushService>());
    var registered = false;
    await push.start((_) async => registered = true);
    expect(registered, isFalse);
    expect(FcmConfig.isSet, isFalse);
  });
}
