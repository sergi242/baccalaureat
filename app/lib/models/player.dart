import 'game_mode.dart';

class Player {
  Player({
    required this.id,
    required this.name,
    required this.avatar,
    this.difficulty,
  });

  static const humanId = 'me';

  final String id;
  final String name;
  final String avatar;

  /// Null for the human player.
  final BotDifficulty? difficulty;

  int total = 0;
  bool eliminated = false;

  /// Round (1-based) in which the player was eliminated.
  int? eliminatedAtRound;

  bool get isBot => difficulty != null;
  bool get isHuman => id == humanId;
}
