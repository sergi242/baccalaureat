enum GameMode {
  /// Classic game against 1 to 5 bots.
  classic,

  /// One against one bot.
  duel,

  /// Lowest total is eliminated after every round until one player remains.
  battleRoyale,

  /// Solo: every answer must be valid, the timer shrinks each round.
  survival,

  /// One round per day, same letter and categories for everyone.
  daily,

  /// Online room (server referee).
  online,

  /// Nearby room on the local network.
  nearby,
}

enum BotDifficulty { easy, medium, hard }

class GameConfig {
  const GameConfig({
    required this.mode,
    required this.categoryIds,
    required this.roundSeconds,
    required this.rounds,
    required this.botCount,
    required this.difficulty,
    required this.letters,
    this.seed,
    this.fullAlphabet = false,
  });

  final GameMode mode;
  final List<String> categoryIds;
  final int roundSeconds;

  /// Number of rounds. Ignored by battle royale (players - 1) and survival
  /// (until failure).
  final int rounds;
  final int botCount;
  final BotDifficulty difficulty;

  /// Letters that can be drawn.
  final List<String> letters;

  /// Fixed seed (daily challenge) or null for a random game.
  final int? seed;

  /// "Partie complète": 26 rounds, every letter of the alphabet once.
  final bool fullAlphabet;
}
