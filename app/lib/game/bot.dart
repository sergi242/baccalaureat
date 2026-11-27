import 'dart:math';

import '../data/dictionary.dart';
import '../models/game_mode.dart';

class BotPlan {
  BotPlan(this.answers, this.finishAtSecond, this.willStop);

  /// categoryId -> answer.
  final Map<String, String> answers;

  /// Elapsed second at which the bot has finished writing.
  final int finishAtSecond;

  /// The bot presses STOP when it finishes (its grid is complete).
  final bool willStop;
}

/// Decides what a bot writes during a round.
class BotBrain {
  BotBrain(this.difficulty, this.random);

  final BotDifficulty difficulty;
  final Random random;

  double get _answerRate => switch (difficulty) {
    BotDifficulty.easy => 0.45,
    BotDifficulty.medium => 0.72,
    BotDifficulty.hard => 0.92,
  };

  /// Share of the round the bot needs to finish, as [min, max].
  (double, double) get _speed => switch (difficulty) {
    BotDifficulty.easy => (0.75, 1.0),
    BotDifficulty.medium => (0.5, 0.9),
    BotDifficulty.hard => (0.35, 0.7),
  };

  BotPlan plan({
    required Dictionary dictionary,
    required List<String> categoryIds,
    required String letter,
    required int roundSeconds,
  }) {
    final answers = <String, String>{};
    var answerable = 0;
    for (final cat in categoryIds) {
      final words = dictionary.wordsFor(cat, letter);
      if (words.isEmpty) continue;
      answerable++;
      if (random.nextDouble() > _answerRate) continue;
      // Easy bots stick to the first, most common words of the list.
      final pool = difficulty == BotDifficulty.easy
          ? words.take(max(3, words.length ~/ 3)).toList()
          : words;
      answers[cat] = pool[random.nextInt(pool.length)];
    }
    final (lo, hi) = _speed;
    final share = lo + random.nextDouble() * (hi - lo);
    final finishAt = max(5, (roundSeconds * share).round());
    final complete = answerable > 0 && answers.length == answerable;
    return BotPlan(answers, finishAt, complete);
  }
}

const botNames = [
  ('Nova', 'bot1'),
  ('Pixel', 'bot2'),
  ('Turbo', 'bot3'),
  ('Luna', 'bot4'),
  ('Blaze', 'bot5'),
  ('Echo', 'bot6'),
  ('Rex', 'bot7'),
  ('Kiwi', 'bot8'),
];
