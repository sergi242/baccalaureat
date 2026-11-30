import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../data/dictionary.dart';
import '../models/game_mode.dart';
import '../models/player.dart';
import '../models/round_result.dart';
import 'bot.dart';
import 'scoring.dart';

enum GamePhase { letterDraw, playing, roundOver, gameOver }

/// Summary handed to the profile when a game ends.
class GameSummary {
  GameSummary({
    required this.mode,
    required this.score,
    required this.rank,
    required this.playerCount,
    required this.rounds,
    required this.validWords,
    required this.uniqueWords,
    required this.perfectRounds,
    required this.stopsFirst,
    required this.survivedRounds,
    this.fullAlphabet = false,
  });

  final GameMode mode;
  final int score;
  final int rank;
  final int playerCount;
  final int rounds;
  final int validWords;
  final int uniqueWords;
  final int perfectRounds;
  final int stopsFirst;
  final int survivedRounds;
  final bool fullAlphabet;

  bool get won => rank == 1 && playerCount > 1;
}

class GameController extends ChangeNotifier {
  GameController({
    required this.config,
    required this.dictionary,
    required String humanName,
    required String humanAvatar,
    Random? random,
    this.onLearn,
  }) : random = random ?? Random(config.seed) {
    players = [
      Player(id: Player.humanId, name: humanName, avatar: humanAvatar),
    ];
    final names = [...botNames]..shuffle(this.random);
    for (var i = 0; i < config.botCount; i++) {
      final (name, avatar) = names[i % names.length];
      players.add(
        Player(
          id: 'bot$i',
          name: name,
          avatar: avatar,
          difficulty: config.difficulty,
        ),
      );
    }
    _letters = _playableLetters();
  }

  final GameConfig config;
  final Dictionary dictionary;

  /// Called with a contested answer that was accepted, so the app can
  /// remember it for the next games.
  final void Function(String categoryId, String word)? onLearn;
  final Random random;

  late final List<Player> players;
  late final List<String> _letters;
  final List<String> _usedLetters = [];

  final List<RoundResult> rounds = [];
  GamePhase phase = GamePhase.letterDraw;
  String letter = '';
  int elapsed = 0;
  int roundNumber = 0;

  /// The human's answers for the round being played.
  final Map<String, String> myAnswers = {};
  Map<String, BotPlan> _plans = {};
  Timer? _timer;

  /// Bots that already finished writing this round (for the live feed).
  final Set<String> finishedBots = {};

  Player get me => players.first;
  List<Player> get activePlayers =>
      players.where((p) => !p.eliminated).toList();
  RoundResult? get lastRound => rounds.isEmpty ? null : rounds.last;

  int get roundSeconds {
    if (config.mode != GameMode.survival) return config.roundSeconds;
    final shrunk = config.roundSeconds * pow(0.9, max(0, roundNumber - 1));
    return max(30, shrunk.round());
  }

  int get secondsLeft => max(0, roundSeconds - elapsed);

  bool get canStop =>
      config.categoryIds.every((c) => (myAnswers[c] ?? '').trim().isNotEmpty);

  /// Letters with words in at least half of the chosen built-in categories.
  List<String> _playableLetters() {
    if (config.fullAlphabet) return config.letters;
    final builtIn = config.categoryIds
        .where((c) => !c.startsWith('custom:'))
        .toList();
    if (builtIn.isEmpty) return config.letters;
    final good = config.letters.where((l) {
      final covered = builtIn.where((c) => dictionary.hasWords(c, l)).length;
      return covered * 2 >= builtIn.length;
    }).toList();
    return good.isEmpty ? config.letters : good;
  }

  /// Draws the next letter. The UI animates, then calls [beginRound].
  void drawLetter() {
    roundNumber++;
    var pool = _letters.where((l) => !_usedLetters.contains(l)).toList();
    if (pool.isEmpty) {
      _usedLetters.clear();
      pool = [..._letters];
    }
    letter = pool[random.nextInt(pool.length)];
    _usedLetters.add(letter);
    phase = GamePhase.letterDraw;
    notifyListeners();
  }

  void beginRound() {
    elapsed = 0;
    myAnswers.clear();
    finishedBots.clear();
    _plans = {
      for (final bot in activePlayers.where((p) => p.isBot))
        bot.id: BotBrain(bot.difficulty!, random).plan(
          dictionary: dictionary,
          categoryIds: config.categoryIds,
          letter: letter,
          roundSeconds: roundSeconds,
        ),
    };
    phase = GamePhase.playing;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => tick());
    notifyListeners();
  }

  /// Advances the round clock by one second. Public for tests.
  @visibleForTesting
  void tick() {
    if (phase != GamePhase.playing) return;
    elapsed++;
    String? stopper;
    for (final entry in _plans.entries) {
      if (elapsed >= entry.value.finishAtSecond) {
        finishedBots.add(entry.key);
        if (entry.value.willStop && stopper == null) stopper = entry.key;
      }
    }
    if (stopper != null) {
      _endRound(stopper);
    } else if (elapsed >= roundSeconds) {
      _endRound(null);
    } else {
      notifyListeners();
    }
  }

  void setAnswer(String categoryId, String value) {
    myAnswers[categoryId] = value;
    // Only rebuild when STOP availability may change.
    notifyListeners();
  }

  void stop() {
    if (phase != GamePhase.playing || !canStop) return;
    _endRound(Player.humanId);
  }

  void _endRound(String? stopperId) {
    _timer?.cancel();
    final answers = <String, Map<String, String>>{
      Player.humanId: Map.of(myAnswers),
      for (final e in _plans.entries) e.key: e.value.answers,
    };
    final round = RoundResult(
      number: roundNumber,
      letter: letter,
      answers: answers,
      results: const {},
      stopperId: stopperId,
      secondsLeft: secondsLeft,
    );
    rounds.add(round);
    _rescore(round);
    phase = GamePhase.roundOver;
    notifyListeners();
  }

  void _rescore(RoundResult round) {
    round.results = scoreRound(
      answers: round.answers,
      letter: round.letter,
      categoryIds: config.categoryIds,
      dictionary: dictionary,
      contested: {Player.humanId: round.contested},
    );
    for (final p in players) {
      p.total = rounds.fold(0, (sum, r) => sum + r.pointsOf(p.id));
    }
  }

  final _voteTimers = <Timer>[];
  final _pendingCasts = <void Function()>[];

  /// Votes still running when the player moves on end at once.
  void settleVotes() {
    for (final t in _voteTimers) {
      t.cancel();
    }
    _voteTimers.clear();
    for (final cast in List.of(_pendingCasts)) {
      cast();
    }
    _pendingCasts.clear();
  }

  /// Contests an unknown answer of the human in the last round. The other
  /// players vote one after the other and the result of the vote decides:
  /// the point is only given when most of them accept the word.
  void contest(String categoryId) {
    final round = lastRound;
    if (round == null || phase != GamePhase.roundOver) return;
    final result = round.results[Player.humanId]?[categoryId];
    if (result == null || result.status != AnswerStatus.unknown) return;
    if (round.votes.containsKey(categoryId)) return;
    final voters = players.where((p) => !p.isHuman).toList();
    final vote = ContestVote(voters.length);
    round.votes[categoryId] = vote;
    if (voters.isEmpty) {
      // Nobody to vote (training alone): the player is trusted.
      vote.state = 'accepted';
      round.contested.add(categoryId);
      dictionary.addWord(categoryId, result.raw);
      onLearn?.call(categoryId, result.raw);
      _rescore(round);
      notifyListeners();
      return;
    }
    for (final (i, bot) in voters.indexed) {
      var done = false;
      void cast() {
        if (done || !vote.open) return;
        done = true;
        // Bots cannot read the word: a generous one says yes more often.
        final yes =
            random.nextDouble() <
            switch (bot.difficulty) {
              BotDifficulty.easy => 0.8,
              BotDifficulty.medium => 0.6,
              _ => 0.45,
            };
        if (yes) {
          vote.yes++;
        } else {
          vote.no++;
        }
        if (vote.yes * 2 > vote.voters) {
          vote.state = 'accepted';
          round.contested.add(categoryId);
          dictionary.addWord(categoryId, result.raw);
          onLearn?.call(categoryId, result.raw);
          _rescore(round);
        } else if ((vote.voters - vote.no) * 2 <= vote.voters) {
          vote.state = 'rejected';
        }
        notifyListeners();
      }

      _pendingCasts.add(cast);
      _voteTimers.add(Timer(Duration(milliseconds: 900 * (i + 1)), cast));
    }
    notifyListeners();
  }

  /// In survival, the human survives a round only if every answer is valid.
  bool get survivedLastRound {
    final r = lastRound?.results[Player.humanId];
    return r != null && r.values.every((a) => a.isValid);
  }

  /// Whether pressing "continue" after this round ends the game.
  bool get isFinalRound => switch (config.mode) {
    GameMode.daily => true,
    GameMode.survival => !survivedLastRound,
    GameMode.battleRoyale => activePlayers.length <= 2,
    _ => roundNumber >= config.rounds,
  };

  /// Player who will be eliminated when continuing (battle royale only).
  Player? get pendingElimination {
    if (config.mode != GameMode.battleRoyale) return null;
    final active = activePlayers;
    if (active.length <= 1) return null;
    final last = lastRound!;
    final sorted = [...active]
      ..sort((a, b) {
        final byTotal = a.total.compareTo(b.total);
        if (byTotal != 0) return byTotal;
        return last.pointsOf(a.id).compareTo(last.pointsOf(b.id));
      });
    return sorted.first;
  }

  void continueGame() {
    if (phase != GamePhase.roundOver) return;
    settleVotes();
    final finalRound = isFinalRound;
    final out = pendingElimination;
    if (out != null) {
      out.eliminated = true;
      out.eliminatedAtRound = roundNumber;
    }
    if (finalRound || (out != null && out.isHuman)) {
      phase = GamePhase.gameOver;
      notifyListeners();
      return;
    }
    drawLetter();
  }

  /// Final ranking. Battle royale ranks by elimination order.
  List<Player> get ranking {
    final list = [...players];
    list.sort((a, b) {
      if (config.mode == GameMode.battleRoyale) {
        final ra = a.eliminatedAtRound ?? 1 << 20;
        final rb = b.eliminatedAtRound ?? 1 << 20;
        if (ra != rb) return rb.compareTo(ra);
      }
      return b.total.compareTo(a.total);
    });
    return list;
  }

  int rankOf(Player p) {
    final list = ranking;
    if (config.mode == GameMode.battleRoyale) return list.indexOf(p) + 1;
    // Ties share the better rank.
    return list.indexWhere((o) => o.total == p.total) + 1;
  }

  GameSummary summary() {
    var valid = 0, unique = 0, perfect = 0, stops = 0;
    for (final r in rounds) {
      final mine = r.results[Player.humanId];
      if (mine == null) continue;
      valid += mine.values.where((a) => a.isValid).length;
      final u = mine.values.where((a) => a.status == AnswerStatus.unique);
      unique += u.length;
      if (u.length == config.categoryIds.length) perfect++;
      if (r.stopperId == Player.humanId) stops++;
    }
    return GameSummary(
      mode: config.mode,
      score: me.total,
      rank: rankOf(me),
      playerCount: players.length,
      rounds: rounds.length,
      validWords: valid,
      uniqueWords: unique,
      perfectRounds: perfect,
      stopsFirst: stops,
      survivedRounds: config.mode == GameMode.survival
          ? rounds.length - (survivedLastRound ? 0 : 1)
          : 0,
      fullAlphabet: config.fullAlphabet && rounds.length >= 26,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final t in _voteTimers) {
      t.cancel();
    }
    super.dispose();
  }
}
