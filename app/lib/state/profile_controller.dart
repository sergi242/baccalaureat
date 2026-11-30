import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game/game_controller.dart';
import '../models/game_mode.dart';
import '../ui/widgets/avatars.dart';

class GameRecord {
  GameRecord({
    required this.date,
    required this.mode,
    required this.score,
    required this.rank,
    required this.playerCount,
  });

  factory GameRecord.fromJson(Map<String, dynamic> j) => GameRecord(
    date: DateTime.parse(j['date'] as String),
    mode: GameMode.values.byName(j['mode'] as String),
    score: j['score'] as int,
    rank: j['rank'] as int,
    playerCount: j['playerCount'] as int,
  );

  final DateTime date;
  final GameMode mode;
  final int score;
  final int rank;
  final int playerCount;

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'mode': mode.name,
    'score': score,
    'rank': rank,
    'playerCount': playerCount,
  };
}

/// Trophy ids. Labels live in the localizations.
enum Trophy {
  firstGame('puzzle'),
  firstWin('trophy'),
  tenWins('ribbon'),
  hundredWords('book'),
  perfectRound('star'),
  speedy('clock'),
  survivor5('shield'),
  survivor10('shield_check'),
  royaleWin('community'),
  level5('gauge'),
  dailyPlayer('calendar');

  const Trophy(this.icon);

  /// Icon name (assets/icons).
  final String icon;
}

/// Daily mission kinds. Labels live in the localizations.
enum MissionKind {
  play,
  win,
  validWords,
  uniqueWords,
  perfectRound,
  stopFirst,
  multiplayer,
  survivalRounds,
  fullAlphabet,
}

class Mission {
  const Mission(this.kind, this.target, this.xp, this.icon);
  final MissionKind kind;
  final int target;
  final int xp;

  /// 3D icon name (assets/icons).
  final String icon;
}

const _missionPool = [
  Mission(MissionKind.play, 3, 40, 'grid'),
  Mission(MissionKind.win, 1, 50, 'trophy'),
  Mission(MissionKind.validWords, 20, 40, 'book'),
  Mission(MissionKind.uniqueWords, 10, 60, 'ribbon_star'),
  Mission(MissionKind.perfectRound, 1, 80, 'star'),
  Mission(MissionKind.stopFirst, 2, 40, 'clock'),
  Mission(MissionKind.multiplayer, 1, 60, 'team'),
  Mission(MissionKind.survivalRounds, 3, 50, 'shield'),
  Mission(MissionKind.fullAlphabet, 1, 150, 'library'),
];

class ProfileController extends ChangeNotifier {
  ProfileController(this._prefs) {
    final raw = _prefs.getString(_key);
    if (raw != null) {
      try {
        _read(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {}
    }
  }

  static const _key = 'profile.v1';
  final SharedPreferences _prefs;

  String pseudo = '';
  String avatar = 'p01';
  int xp = 0;
  int gamesPlayed = 0;
  int wins = 0;
  int totalPoints = 0;
  int bestScore = 0;
  int validWords = 0;
  int uniqueWords = 0;
  int bestSurvival = 0;
  Map<String, int> dailyScores = {};
  List<GameRecord> history = [];
  Set<Trophy> trophies = {};

  /// The reward for creating a real account was given.
  bool accountBonusClaimed = false;

  String _missionDay = '';
  Map<String, int> _missionProgress = {};
  Set<String> _missionClaimed = {};

  /// Today's 3 missions, the same for every player on a given day.
  List<Mission> missions([DateTime? day]) {
    final d = day ?? DateTime.now();
    final pool = [..._missionPool]
      ..shuffle(Random(d.year * 10000 + d.month * 100 + d.day));
    return pool.take(3).toList();
  }

  void _rollMissionDay([DateTime? now]) {
    final key = dayKey(now ?? DateTime.now());
    if (key != _missionDay) {
      _missionDay = key;
      _missionProgress = {};
      _missionClaimed = {};
    }
  }

  int missionProgress(MissionKind k) {
    _rollMissionDay();
    return _missionProgress[k.name] ?? 0;
  }

  bool missionClaimed(MissionKind k) {
    _rollMissionDay();
    return _missionClaimed.contains(k.name);
  }

  bool missionDone(Mission m) => missionProgress(m.kind) >= m.target;

  /// Missions done but not claimed yet (badge on the home screen).
  int get missionsToClaim =>
      missions().where((m) => missionDone(m) && !missionClaimed(m.kind)).length;

  /// Gives the mission reward. Returns the xp gained (0 if not possible).
  int claimMission(Mission m) {
    if (!missionDone(m) || missionClaimed(m.kind)) return 0;
    _missionClaimed.add(m.kind.name);
    xp += m.xp;
    if (level >= 5) trophies.add(Trophy.level5);
    _save();
    return m.xp;
  }

  void _countMissions(GameSummary s) {
    void add(MissionKind k, int n) {
      if (n > 0) _missionProgress[k.name] = (_missionProgress[k.name] ?? 0) + n;
    }

    add(MissionKind.play, 1);
    add(MissionKind.win, s.won ? 1 : 0);
    add(MissionKind.validWords, s.validWords);
    add(MissionKind.uniqueWords, s.uniqueWords);
    add(MissionKind.perfectRound, s.perfectRounds);
    add(MissionKind.stopFirst, s.stopsFirst);
    add(
      MissionKind.multiplayer,
      s.mode == GameMode.online || s.mode == GameMode.nearby ? 1 : 0,
    );
    add(MissionKind.survivalRounds, s.survivedRounds);
    add(MissionKind.fullAlphabet, s.fullAlphabet ? 1 : 0);
  }

  static final avatars = avatarChoices;

  bool get hasPseudo => pseudo.trim().isNotEmpty;

  /// Total xp needed to reach [level] (level 1 = 0 xp).
  static int xpForLevel(int level) => 50 * (level - 1) * level;

  int get level {
    var l = 1;
    while (xp >= xpForLevel(l + 1)) {
      l++;
    }
    return l;
  }

  /// Progress inside the current level, 0..1.
  double get levelProgress {
    final from = xpForLevel(level);
    final to = xpForLevel(level + 1);
    return (xp - from) / (to - from);
  }

  double get winRate => gamesPlayed == 0 ? 0 : wins / gamesPlayed;

  static String dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  int? dailyScore(DateTime day) => dailyScores[dayKey(day)];

  void _read(Map<String, dynamic> j) {
    pseudo = j['pseudo'] as String? ?? '';
    avatar = j['avatar'] as String? ?? avatar;
    xp = j['xp'] as int? ?? 0;
    gamesPlayed = j['gamesPlayed'] as int? ?? 0;
    wins = j['wins'] as int? ?? 0;
    totalPoints = j['totalPoints'] as int? ?? 0;
    bestScore = j['bestScore'] as int? ?? 0;
    validWords = j['validWords'] as int? ?? 0;
    uniqueWords = j['uniqueWords'] as int? ?? 0;
    bestSurvival = j['bestSurvival'] as int? ?? 0;
    dailyScores = (j['dailyScores'] as Map?)?.cast<String, int>() ?? {};
    history = ((j['history'] as List?) ?? [])
        .map((e) => GameRecord.fromJson(e as Map<String, dynamic>))
        .toList();
    trophies = ((j['trophies'] as List?) ?? [])
        .map((e) => Trophy.values.asNameMap()[e])
        .whereType<Trophy>()
        .toSet();
    accountBonusClaimed = j['accountBonusClaimed'] as bool? ?? false;
    _missionDay = j['missionDay'] as String? ?? '';
    _missionProgress =
        (j['missionProgress'] as Map?)?.cast<String, int>() ?? {};
    _missionClaimed = ((j['missionClaimed'] as List?) ?? [])
        .cast<String>()
        .toSet();
  }

  void _save() {
    _prefs.setString(
      _key,
      jsonEncode({
        'pseudo': pseudo,
        'avatar': avatar,
        'xp': xp,
        'gamesPlayed': gamesPlayed,
        'wins': wins,
        'totalPoints': totalPoints,
        'bestScore': bestScore,
        'validWords': validWords,
        'uniqueWords': uniqueWords,
        'bestSurvival': bestSurvival,
        'dailyScores': dailyScores,
        'history': history.map((e) => e.toJson()).toList(),
        'trophies': trophies.map((e) => e.name).toList(),
        'accountBonusClaimed': accountBonusClaimed,
        'missionDay': _missionDay,
        'missionProgress': _missionProgress,
        'missionClaimed': _missionClaimed.toList(),
      }),
    );
    notifyListeners();
  }

  /// Reward for creating a real account, once. Returns the xp given.
  int claimAccountBonus() {
    if (accountBonusClaimed) return 0;
    accountBonusClaimed = true;
    xp += accountBonusXp;
    _save();
    return accountBonusXp;
  }

  static const accountBonusXp = 100;

  void setIdentity({String? pseudo, String? avatar}) {
    if (pseudo != null) this.pseudo = pseudo.trim();
    if (avatar != null) this.avatar = avatar;
    _save();
  }

  /// XP earned for a game: participation, half the points, win bonus.
  static int xpFor(GameSummary s) =>
      20 + s.score ~/ 2 + (s.won ? 50 : 0) + s.survivedRounds * 10;

  /// Records a finished game. Returns xp gained and new trophies.
  (int, List<Trophy>) record(GameSummary s, {DateTime? now}) {
    final date = now ?? DateTime.now();
    _rollMissionDay(date);
    _countMissions(s);
    final before = {...trophies};
    final gained = xpFor(s);
    xp += gained;
    gamesPlayed++;
    if (s.won) wins++;
    totalPoints += s.score;
    bestScore = max(bestScore, s.score);
    validWords += s.validWords;
    uniqueWords += s.uniqueWords;
    if (s.mode == GameMode.survival) {
      bestSurvival = max(bestSurvival, s.survivedRounds);
    }
    if (s.mode == GameMode.daily) {
      final key = dayKey(date);
      dailyScores[key] = max(dailyScores[key] ?? 0, s.score);
    }
    history.insert(
      0,
      GameRecord(
        date: date,
        mode: s.mode,
        score: s.score,
        rank: s.rank,
        playerCount: s.playerCount,
      ),
    );
    if (history.length > 50) history = history.sublist(0, 50);

    trophies.add(Trophy.firstGame);
    if (wins >= 1) trophies.add(Trophy.firstWin);
    if (wins >= 10) trophies.add(Trophy.tenWins);
    if (validWords >= 100) trophies.add(Trophy.hundredWords);
    if (s.perfectRounds > 0) trophies.add(Trophy.perfectRound);
    if (s.stopsFirst > 0) trophies.add(Trophy.speedy);
    if (bestSurvival >= 5) trophies.add(Trophy.survivor5);
    if (bestSurvival >= 10) trophies.add(Trophy.survivor10);
    if (s.mode == GameMode.battleRoyale && s.won) {
      trophies.add(Trophy.royaleWin);
    }
    if (level >= 5) trophies.add(Trophy.level5);
    if (s.mode == GameMode.daily) trophies.add(Trophy.dailyPlayer);

    _save();
    return (gained, trophies.difference(before).toList());
  }
}
