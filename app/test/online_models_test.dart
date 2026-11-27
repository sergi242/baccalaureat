import 'package:flutter_test/flutter_test.dart';
import 'package:petit_bac/online/models.dart';
import 'package:petit_bac/online/realtime.dart';

void main() {
  test('parses a server snapshot in review', () {
    final room = RoomState.fromJson({
      'code': 'ABC234',
      'status': 'playing',
      'visibility': 'private',
      'mode': 'teams',
      'language': 'fr',
      'host_id': 1,
      'settings': {
        'round_seconds': 60,
        'full_alphabet': true,
        'max_players': 4,
      },
      'categories': [
        {'id': 'animal', 'name': 'Animal', 'custom': false},
        {'id': 'custom:Truc', 'name': 'Truc', 'custom': true},
      ],
      'current_round': 3,
      'total_rounds': 26,
      'players': [
        {
          'id': 1,
          'name': 'Léa',
          'avatar': 'p03',
          'country': 'FR',
          'level': 2,
          'team': 1,
          'score': 30,
          'active': true,
        },
        {
          'id': 2,
          'name': 'Tom',
          'avatar': 'p04',
          'country': null,
          'level': 1,
          'team': 2,
          'score': 15,
          'active': false,
        },
      ],
      'teams': [
        {'team': 1, 'score': 30},
        {'team': 2, 'score': 15},
      ],
      'round': {
        'number': 3,
        'letter': 'P',
        'status': 'review',
        'starts_at': 1000,
        'ends_at': 61000,
        'collect_until': 20000,
        'stopped_by': 1,
        'submitted': [1, 2],
      },
      'results': {
        'round': 3,
        'letter': 'P',
        'answers': {
          '1': {
            'animal': {
              'id': 9,
              'value': 'Panda',
              'status': 'unique',
              'points': 10,
              'corrected': null,
              'contest': null,
              'yes': 0,
              'no': 0,
            },
          },
        },
      },
      'ranking': null,
      'server_now': 5000,
    });
    expect(room.isTeams, isTrue);
    expect(room.fullAlphabet, isTrue);
    expect(room.activePlayers.length, 1);
    expect(room.teamScores, {1: 30, 2: 15});
    expect(room.round!.submitted, {1, 2});
    expect(room.results![1]!['animal']!.points, 10);
    expect(room.player(2)!.name, 'Tom');
  });

  test('realtime url follows the Pusher protocol', () {
    final url = RealtimeClient.buildUrl(
      scheme: 'https',
      host: 'bac.example',
      port: 443,
      key: 'k',
    );
    expect(
      url.toString(),
      startsWith('wss://bac.example:443/app/k?protocol=7'),
    );
  });
}
