import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game/game_controller.dart';
import '../models/game_mode.dart';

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
  firstGame('🎮'),
  firstWin('🏆'),
  tenWins('👑'),
  hundredWords('📚'),
  perfectRound('💎'),
  speedy('⚡'),
  survivor5('🛡️'),
  survivor10('🔥'),
  royaleWin('🎯'),
  level5('⭐'),
  dailyPlayer('📅');

  const Trophy(this.icon);
  final String icon;
}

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
  String avatar = '🦊';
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

  static const avatars = [
    '🦊', '🐼', '🐯', '🦁', '🐸', '🐙', '🦄', '🐲', //
    '🐺', '🦉', '🐵', '🐧', '🦈', '🐝', '👽', '🤠',
  ];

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
      }),
    );
    notifyListeners();
  }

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
