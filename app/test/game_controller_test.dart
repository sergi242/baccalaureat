import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:petit_bac/game/game_controller.dart';
import 'package:petit_bac/models/game_mode.dart';
import 'package:petit_bac/models/player.dart';

import 'test_helpers.dart';

void main() {
  final d = loadTestDictionary('fr');
  const cats = ['animal', 'country', 'fruit', 'job'];

  GameController make(GameMode mode, {int bots = 2, int rounds = 2}) =>
      GameController(
        config: GameConfig(
          mode: mode,
          categoryIds: cats,
          roundSeconds: 60,
          rounds: rounds,
          botCount: bots,
          difficulty: BotDifficulty.hard,
          letters: const ['B', 'C', 'P'],
        ),
        dictionary: d,
        humanName: 'Moi',
        humanAvatar: 'p04',
        random: Random(7),
      );

  void playRound(GameController g, {bool fill = true}) {
    g.beginRound();
    if (fill) {
      // Take valid words from the dictionary for the drawn letter.
      for (final c in cats) {
        g.setAnswer(c, d.wordsFor(c, g.letter).last);
      }
      g.stop();
    } else {
      while (g.phase == GamePhase.playing) {
        g.tick();
      }
    }
  }

  test('classic game runs the configured rounds then ends', () {
    final g = make(GameMode.classic);
    g.drawLetter();
    expect(g.phase, GamePhase.letterDraw);
    playRound(g);
    expect(g.phase, GamePhase.roundOver);
    expect(g.lastRound!.stopperId, Player.humanId);
    expect(g.me.total, greaterThan(0));
    expect(g.isFinalRound, isFalse);
    g.continueGame();
    final firstLetter = g.rounds.first.letter;
    expect(g.letter, isNot(firstLetter));
    playRound(g);
    expect(g.isFinalRound, isTrue);
    g.continueGame();
    expect(g.phase, GamePhase.gameOver);
    final s = g.summary();
    expect(s.rounds, 2);
    expect(s.validWords, greaterThan(0));
    g.dispose();
  });

  test('STOP needs every box filled', () {
    final g = make(GameMode.classic)..drawLetter();
    g.beginRound();
    g.setAnswer('animal', 'Panda');
    g.stop();
    expect(g.phase, GamePhase.playing);
    g.dispose();
  });

  test('timer or a bot ends the round', () {
    final g = make(GameMode.classic, bots: 3)..drawLetter();
    playRound(g, fill: false);
    expect(g.phase, GamePhase.roundOver);
    expect(g.elapsed, lessThanOrEqualTo(60));
    g.dispose();
  });

  test('battle royale eliminates one player per round', () {
    final g = make(GameMode.battleRoyale, bots: 3)..drawLetter();
    var guard = 0;
    while (g.phase != GamePhase.gameOver && guard++ < 10) {
      playRound(g);
      g.continueGame();
    }
    expect(g.phase, GamePhase.gameOver);
    expect(g.players.where((p) => p.eliminated).length, inInclusiveRange(1, 3));
    expect(g.ranking.first.eliminated, isFalse);
    g.dispose();
  });

  test('survival ends on the first invalid answer', () {
    final g = make(GameMode.survival, bots: 0)..drawLetter();
    playRound(g);
    expect(g.survivedLastRound, isTrue);
    g.continueGame();
    expect(g.phase, GamePhase.letterDraw);
    expect(g.roundSeconds, lessThan(60));
    g.beginRound();
    for (final c in cats) {
      g.setAnswer(c, 'Zzzz');
    }
    g.stop();
    expect(g.survivedLastRound, isFalse);
    g.continueGame();
    expect(g.phase, GamePhase.gameOver);
    expect(g.summary().survivedRounds, 1);
    g.dispose();
  });

  test('contesting an unknown answer gives points', () {
    final g = make(GameMode.classic, bots: 0)..drawLetter();
    g.beginRound();
    final word = '${g.letter}rrrrrr';
    for (final c in cats) {
      g.setAnswer(c, word);
    }
    g.stop();
    expect(g.me.total, 0);
    g.contest('animal');
    expect(g.me.total, 10);
    g.dispose();
  });

  test('a contest is decided by the vote of the other players', () {
    for (final (yes, expected) in [(0.0, 10), (0.99, 0)]) {
      final g = GameController(
        config: const GameConfig(
          mode: GameMode.classic,
          categoryIds: cats,
          roundSeconds: 60,
          rounds: 1,
          botCount: 3,
          difficulty: BotDifficulty.medium,
          letters: ['P'],
        ),
        // A fresh dictionary: an accepted word is learned.
        dictionary: loadTestDictionary('fr'),
        humanName: 'Moi',
        humanAvatar: 'p04',
        random: _FixedRandom(yes),
      )..drawLetter();
      g.beginRound();
      for (final c in cats) {
        g.setAnswer(c, 'Pqxzjkv');
      }
      g.stop();
      g.contest('animal');
      // The vote is open: nothing is given yet.
      expect(g.lastRound!.votes['animal']!.open, true);
      expect(g.me.total, 0);
      g.settleVotes();
      final vote = g.lastRound!.votes['animal']!;
      expect(vote.state, expected > 0 ? 'accepted' : 'rejected');
      expect(g.me.total, expected);
      g.dispose();
    }
  });
}

/// A random source that always answers [value] (a bot's vote is a coin flip).
class _FixedRandom implements Random {
  _FixedRandom(this.value);
  final double value;
  @override
  double nextDouble() => value;
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => value < 0.5;
}
