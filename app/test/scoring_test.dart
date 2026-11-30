import 'package:flutter_test/flutter_test.dart';
import 'package:petit_bac/game/scoring.dart';
import 'package:petit_bac/models/round_result.dart';

import 'test_helpers.dart';

void main() {
  final d = loadTestDictionary('fr');
  const cats = ['animal', 'country', 'fruit', 'custom:Instrument'];

  Map<String, Map<String, AnswerResult>> score(
    Map<String, Map<String, String>> answers, {
    Map<String, Set<String>> contested = const {},
  }) => scoreRound(
    answers: answers,
    letter: 'P',
    categoryIds: cats,
    dictionary: d,
    contested: contested,
  );

  test('unique 10, duplicate 0, invalid 0', () {
    final r = score({
      'me': {'animal': 'Panda', 'country': 'Pérou', 'fruit': 'Banane'},
      'bot': {'animal': 'panda', 'country': 'Portugal', 'fruit': ''},
    });
    expect(r['me']!['animal']!.status, AnswerStatus.shared);
    expect(r['me']!['animal']!.points, Points.shared);
    expect(r['me']!['country']!.status, AnswerStatus.unique);
    expect(r['me']!['country']!.points, Points.unique);
    expect(r['me']!['fruit']!.status, AnswerStatus.wrongLetter);
    expect(r['bot']!['fruit']!.status, AnswerStatus.empty);
    expect(r['me']!['custom:Instrument']!.status, AnswerStatus.empty);
  });

  test('typos still count and share with the right spelling', () {
    final r = score({
      'me': {'animal': 'Pingouain'},
      'bot': {'animal': 'Pingouin'},
    });
    expect(r['me']!['animal']!.status, AnswerStatus.shared);
    expect(r['me']!['animal']!.corrected, 'Pingouin');
  });

  test('unknown answers score 0 until contested', () {
    final answers = {
      'me': {'custom:Instrument': 'Piano', 'animal': 'Pokémon'},
    };
    final before = score(answers);
    expect(before['me']!['custom:Instrument']!.status, AnswerStatus.unknown);
    expect(before['me']!['custom:Instrument']!.points, 0);

    final after = score(
      answers,
      contested: {
        'me': {'custom:Instrument'},
      },
    );
    expect(after['me']!['custom:Instrument']!.points, Points.unique);
    expect(after['me']!['custom:Instrument']!.contested, isTrue);
    expect(after['me']!['animal']!.points, 0);
  });
}
