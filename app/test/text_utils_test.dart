import 'package:flutter_test/flutter_test.dart';
import 'package:petit_bac/core/text_utils.dart';

void main() {
  test('normalizes accents, case and punctuation', () {
    expect(normalizeText("  L'Oréal "), 'l oreal');
    expect(answerKey('Éléphant'), 'elephant');
    expect(answerKey('Cœur'), 'coeur');
    expect(answerKey('São-Paulo'), 'saopaulo');
  });

  test('first letter ignores accents and leading punctuation', () {
    expect(firstLetter('Écureuil'), 'E');
    expect(firstLetter("  'zèbre"), 'Z');
    expect(firstLetter('   '), isNull);
    expect(startsWithLetter('Âne', 'A'), isTrue);
    expect(startsWithLetter('Banane', 'A'), isFalse);
  });

  test('bounded levenshtein', () {
    expect(boundedLevenshtein('girafe', 'giraffe', 2), 1);
    expect(boundedLevenshtein('chat', 'chien', 1), 2);
    expect(boundedLevenshtein('abc', 'abc', 0), 0);
  });
}
