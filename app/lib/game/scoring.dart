import '../core/text_utils.dart';
import '../data/dictionary.dart';
import '../models/round_result.dart';

class Points {
  static const unique = 10;
  static const shared = 0; // a duplicate scores nothing
}

/// Scores every answer of a round.
///
/// [answers] is playerId -> categoryId -> raw answer.
/// [contested] is playerId -> categoryIds whose unknown answer was contested
/// and accepted. A contested answer counts as valid (10 if unique, 5 if
/// shared).
Map<String, Map<String, AnswerResult>> scoreRound({
  required Map<String, Map<String, String>> answers,
  required String letter,
  required List<String> categoryIds,
  required Dictionary dictionary,
  Map<String, Set<String>> contested = const {},
}) {
  // First pass: validity and comparison key of each answer.
  final status = <String, Map<String, AnswerStatus>>{};
  final keys = <String, Map<String, String>>{};
  final corrected = <String, Map<String, String?>>{};
  final contestedOk = <String, Map<String, bool>>{};

  for (final playerEntry in answers.entries) {
    final pid = playerEntry.key;
    status[pid] = {};
    keys[pid] = {};
    corrected[pid] = {};
    contestedOk[pid] = {};
    for (final cat in categoryIds) {
      final raw = (playerEntry.value[cat] ?? '').trim();
      if (answerKey(raw).isEmpty) {
        status[pid]![cat] = AnswerStatus.empty;
        continue;
      }
      if (!startsWithLetter(raw, letter)) {
        status[pid]![cat] = AnswerStatus.wrongLetter;
        continue;
      }
      final match = dictionary.lookup(cat, raw);
      if (match.accepted) {
        status[pid]![cat] = AnswerStatus.unique; // refined below
        keys[pid]![cat] = answerKey(match.canonical!);
        if (match.kind == MatchKind.typo) {
          corrected[pid]![cat] = match.canonical;
        }
      } else if (contested[pid]?.contains(cat) ?? false) {
        status[pid]![cat] = AnswerStatus.unique;
        keys[pid]![cat] = answerKey(raw);
        contestedOk[pid]![cat] = true;
      } else {
        status[pid]![cat] = AnswerStatus.unknown;
      }
    }
  }

  // Second pass: unique or shared.
  final results = <String, Map<String, AnswerResult>>{};
  for (final pid in answers.keys) {
    results[pid] = {};
    for (final cat in categoryIds) {
      var s = status[pid]![cat]!;
      var points = 0;
      if (s == AnswerStatus.unique) {
        final key = keys[pid]![cat];
        final duplicates = answers.keys
            .where((other) => other != pid && keys[other]![cat] == key)
            .length;
        s = duplicates > 0 ? AnswerStatus.shared : AnswerStatus.unique;
        points = duplicates > 0 ? Points.shared : Points.unique;
      }
      results[pid]![cat] = AnswerResult(
        raw: (answers[pid]![cat] ?? '').trim(),
        status: s,
        points: points,
        corrected: corrected[pid]![cat],
        contested: contestedOk[pid]![cat] ?? false,
      );
    }
  }
  return results;
}
