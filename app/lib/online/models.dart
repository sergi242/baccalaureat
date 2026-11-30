/// Parsed views of the server room snapshot (see backend Snapshot.php).
library;

class OnlineUser {
  OnlineUser.fromJson(Map<String, dynamic> j)
    : id = j['id'] as int,
      name = j['name'] as String,
      avatar = j['avatar'] as String? ?? 'p01',
      country = j['country'] as String?,
      level = j['level'] as int? ?? 1;

  final int id;
  final String name;
  final String avatar;
  final String? country;
  final int level;
}

class Me extends OnlineUser {
  Me.fromJson(super.j)
    : friendCode = j['friend_code'] as String,
      xp = j['xp'] as int? ?? 0,
      games = (j['stats'] as Map?)?['games'] as int? ?? 0,
      wins = (j['stats'] as Map?)?['wins'] as int? ?? 0,
      points = (j['stats'] as Map?)?['points'] as int? ?? 0,
      hasAccount = j['has_account'] as bool? ?? false,
      email = j['email'] as String?,
      providers = ((j['providers'] as List?) ?? const []).cast<String>(),
      super.fromJson();

  final String friendCode;
  final int xp;
  final int games;
  final int wins;
  final int points;

  /// A real account (email or social login), not just a nickname.
  final bool hasAccount;
  final String? email;
  final List<String> providers;
}

class RoomPlayerView extends OnlineUser {
  RoomPlayerView.fromJson(super.j)
    : team = j['team'] as int?,
      score = j['score'] as int? ?? 0,
      active = j['active'] as bool? ?? true,
      super.fromJson();

  final int? team;
  final int score;
  final bool active;
}

class OnlineCategory {
  OnlineCategory.fromJson(Map<String, dynamic> j)
    : id = j['id'] as String,
      name = j['name'] as String,
      custom = j['custom'] as bool? ?? false;

  final String id;
  final String name;
  final bool custom;
}

class RoundView {
  RoundView.fromJson(Map<String, dynamic> j)
    : number = j['number'] as int,
      letter = j['letter'] as String,
      status = j['status'] as String,
      startsAt = j['starts_at'] as int,
      endsAt = j['ends_at'] as int,
      collectUntil = j['collect_until'] as int?,
      reviewUntil = j['review_until'] as int?,
      stoppedBy = j['stopped_by'] as int?,
      submitted = ((j['submitted'] as List?) ?? []).cast<int>().toSet();

  final int number;
  final String letter;

  /// playing | collecting | review
  final String status;
  final int startsAt;
  final int endsAt;
  final int? collectUntil;

  /// Tournament matches: when the next round starts by itself.
  final int? reviewUntil;
  final int? stoppedBy;
  final Set<int> submitted;
}

class OnlineAnswer {
  OnlineAnswer.fromJson(Map<String, dynamic> j)
    : id = j['id'] as int,
      value = j['value'] as String? ?? '',
      status = j['status'] as String,
      points = j['points'] as int? ?? 0,
      corrected = j['corrected'] as String?,
      contest = j['contest'] as String?,
      yes = j['yes'] as int? ?? 0,
      no = j['no'] as int? ?? 0;

  final int id;
  final String value;

  /// unique | shared | empty | wrong_letter | unknown
  final String status;
  final int points;
  final String? corrected;

  /// null | open | accepted | rejected
  final String? contest;
  final int yes;
  final int no;
}

class RankRow {
  RankRow.fromJson(Map<String, dynamic> j)
    : userId = j['user_id'] as int,
      score = j['score'] as int,
      rank = j['rank'] as int,
      team = j['team'] as int?;

  final int userId;
  final int score;
  final int rank;
  final int? team;
}

class RoomState {
  RoomState.fromJson(Map<String, dynamic> j)
    : code = j['code'] as String,
      status = j['status'] as String,
      visibility = j['visibility'] as String,
      mode = j['mode'] as String,
      language = j['language'] as String,
      hostId = j['host_id'] as int,
      settings = Map<String, dynamic>.from(j['settings'] as Map),
      categories = (j['categories'] as List)
          .map((e) => OnlineCategory.fromJson(e as Map<String, dynamic>))
          .toList(),
      currentRound = j['current_round'] as int? ?? 0,
      totalRounds = j['total_rounds'] as int? ?? 0,
      players = (j['players'] as List)
          .map((e) => RoomPlayerView.fromJson(e as Map<String, dynamic>))
          .toList(),
      teamScores = {
        for (final t in (j['teams'] as List?) ?? const [])
          (t as Map)['team'] as int: t['score'] as int,
      },
      round = j['round'] == null
          ? null
          : RoundView.fromJson(j['round'] as Map<String, dynamic>),
      results = _results(j['results']),
      ranking = (j['ranking'] as List?)
          ?.map((e) => RankRow.fromJson(e as Map<String, dynamic>))
          .toList(),
      serverNow = j['server_now'] as int,
      tournament = j['tournament'] == null
          ? null
          : TournamentRef.fromJson(j['tournament'] as Map<String, dynamic>),
      suddenDeath = j['sudden_death'] as bool? ?? false;

  static Map<int, Map<String, OnlineAnswer>>? _results(dynamic r) {
    if (r == null) return null;
    final answers = (r as Map)['answers'];
    if (answers is! Map) return {};
    return {
      for (final e in answers.entries)
        int.parse('${e.key}'): {
          for (final a in (e.value as Map).entries)
            a.key as String: OnlineAnswer.fromJson(
              a.value as Map<String, dynamic>,
            ),
        },
    };
  }

  final String code;

  /// waiting | playing | finished
  final String status;
  final String visibility;
  final String mode;
  final String language;
  final int hostId;
  final Map<String, dynamic> settings;
  final List<OnlineCategory> categories;
  final int currentRound;
  final int totalRounds;
  final List<RoomPlayerView> players;
  final Map<int, int> teamScores;
  final RoundView? round;

  /// userId -> categoryId -> answer, when the round is in review.
  final Map<int, Map<String, OnlineAnswer>>? results;
  final List<RankRow>? ranking;
  final int serverNow;

  /// Set when this room is a match of a tournament.
  final TournamentRef? tournament;
  final bool suddenDeath;

  List<RoomPlayerView> get activePlayers =>
      players.where((p) => p.active).toList();
  bool get isTeams => mode == 'teams';
  bool get isPublic => visibility == 'public';
  bool get fullAlphabet => settings['full_alphabet'] as bool? ?? false;
  int get maxPlayers => settings['max_players'] as int? ?? 8;

  RoomPlayerView? player(int id) {
    for (final p in players) {
      if (p.id == id) return p;
    }
    return null;
  }
}

class ChatMessage {
  ChatMessage.fromJson(Map<String, dynamic> j)
    : id = j['id'] as int,
      userId = j['user_id'] as int,
      body = j['body'] as String,
      at = j['at'] as int;

  final int id;
  final int userId;
  final String body;
  final int at;
}

/// Tournament a match room belongs to.
class TournamentRef {
  TournamentRef.fromJson(Map<String, dynamic> j)
    : code = j['code'] as String,
      name = j['name'] as String,
      round = j['round'] as int,
      rounds = j['rounds'] as int;

  final String code;
  final String name;
  final int round;
  final int rounds;
}

/// A room snapshot and its latest chat messages.
class RoomBundle {
  RoomBundle(this.room, this.messages);
  final RoomState room;
  final List<ChatMessage> messages;

  factory RoomBundle.fromJson(dynamic j) => RoomBundle(
    RoomState.fromJson(j['room'] as Map<String, dynamic>),
    ((j['messages'] as List?) ?? [])
        .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>))
        .toList(),
  );
}
