enum AnswerStatus {
  /// Valid and nobody else gave it.
  unique,

  /// Valid but at least one other player gave the same answer.
  shared,

  /// Nothing written.
  empty,

  /// Does not start with the drawn letter.
  wrongLetter,

  /// Not found in the dictionary. The player can contest it.
  unknown,
}

class AnswerResult {
  const AnswerResult({
    required this.raw,
    required this.status,
    required this.points,
    this.corrected,
    this.contested = false,
  });

  /// What the player typed.
  final String raw;
  final AnswerStatus status;
  final int points;

  /// Dictionary spelling when the answer was accepted with a typo.
  final String? corrected;

  /// The player contested an unknown answer and it was accepted.
  final bool contested;

  bool get isValid =>
      status == AnswerStatus.unique || status == AnswerStatus.shared;
}

class RoundResult {
  RoundResult({
    required this.number,
    required this.letter,
    required this.answers,
    required this.results,
    required this.stopperId,
    required this.secondsLeft,
  });

  final int number;
  final String letter;

  /// playerId -> categoryId -> raw answer.
  final Map<String, Map<String, String>> answers;

  /// playerId -> categoryId -> scored answer. Rebuilt after a contest.
  Map<String, Map<String, AnswerResult>> results;

  /// Who pressed STOP, null when the timer ran out.
  final String? stopperId;
  final int secondsLeft;

  /// categoryIds the human contested in this round.
  final Set<String> contested = {};

  int pointsOf(String playerId) => (results[playerId] ?? const {}).values.fold(
    0,
    (sum, r) => sum + r.points,
  );
}
