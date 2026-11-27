import 'models.dart';

class TournamentPlayerView extends OnlineUser {
  TournamentPlayerView.fromJson(super.j)
    : seed = j['seed'] as int?,
      eliminatedRound = j['eliminated_round'] as int?,
      super.fromJson();

  final int? seed;
  final int? eliminatedRound;
}

class TournamentMatchView {
  TournamentMatchView.fromJson(Map<String, dynamic> j)
    : id = j['id'] as int,
      round = j['round'] as int,
      slot = j['slot'] as int,
      player1Id = j['player1_id'] as int?,
      player2Id = j['player2_id'] as int?,
      winnerId = j['winner_id'] as int?,
      status = j['status'] as String,
      result = j['result'] as String?,
      roomCode = j['room_code'] as String?,
      readyUntil = j['ready_until'] as int?;

  final int id;
  final int round;
  final int slot;
  final int? player1Id;
  final int? player2Id;
  final int? winnerId;

  /// pending | ready | done
  final String status;

  /// normal | tiebreak | forfeit | walkover | bye
  final String? result;
  final String? roomCode;
  final int? readyUntil;

  bool involves(int userId) => player1Id == userId || player2Id == userId;
  bool get isDone => status == 'done';
  bool get isBye => result == 'bye';
}

class TournamentSummary {
  TournamentSummary.fromJson(Map<String, dynamic> j)
    : code = j['code'] as String,
      name = j['name'] as String,
      status = j['status'] as String,
      players = j['players'] as int,
      maxPlayers = j['max_players'] as int;

  final String code;
  final String name;
  final String status;
  final int players;
  final int maxPlayers;
}

class TournamentState {
  TournamentState.fromJson(Map<String, dynamic> j)
    : code = j['code'] as String,
      name = j['name'] as String,
      status = j['status'] as String,
      hostId = j['host_id'] as int,
      maxPlayers = j['max_players'] as int,
      size = j['size'] as int?,
      rounds = j['rounds'] as int? ?? 0,
      championId = j['champion_id'] as int?,
      roundSeconds = (j['settings'] as Map)['round_seconds'] as int? ?? 60,
      categoryCount = ((j['settings'] as Map)['category_ids'] as List).length,
      players = (j['players'] as List)
          .map((e) => TournamentPlayerView.fromJson(e as Map<String, dynamic>))
          .toList(),
      matches = (j['matches'] as List)
          .map((e) => TournamentMatchView.fromJson(e as Map<String, dynamic>))
          .toList(),
      serverNow = j['server_now'] as int;

  final String code;
  final String name;

  /// registering | running | finished | cancelled
  final String status;
  final int hostId;
  final int maxPlayers;
  final int? size;
  final int rounds;
  final int? championId;
  final int roundSeconds;
  final int categoryCount;
  final List<TournamentPlayerView> players;
  final List<TournamentMatchView> matches;
  final int serverNow;

  bool get isRegistering => status == 'registering';
  bool get isRunning => status == 'running';
  bool get isFinished => status == 'finished';

  TournamentPlayerView? player(int? id) {
    for (final p in players) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<TournamentMatchView> matchesOfRound(int round) =>
      matches.where((m) => m.round == round).toList()
        ..sort((a, b) => a.slot - b.slot);

  /// My open match (both players known, room created, not finished).
  TournamentMatchView? myOpenMatch(int me) {
    for (final m in matches) {
      if (m.involves(me) && m.status == 'ready' && m.roomCode != null) return m;
    }
    return null;
  }

  /// Round where I was knocked out, null while I am still in.
  int? eliminatedRound(int me) => player(me)?.eliminatedRound;
}
