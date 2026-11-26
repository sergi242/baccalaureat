import 'package:flutter_test/flutter_test.dart';
import 'package:petit_bac/data/dictionary.dart';

import 'test_helpers.dart';

void main() {
  for (final lang in supportedGameLanguages) {
    test('$lang dictionary loads with localized category names', () {
      final d = loadTestDictionary(lang);
      expect(d.categories.length, builtInCategoryOrder.length);
      for (final c in d.categories) {
        if (c.id == 'expression') continue;
        expect(d.wordCount(c.id), greaterThan(30), reason: '${c.id} ($lang)');
      }
      // Default grid is playable with common letters.
      for (final cat in defaultCategoryIds) {
        expect(d.hasWords(cat, 'B'), isTrue, reason: '$cat B ($lang)');
      }
    });
  }

  test('exact, plural and typo matches', () {
    final d = loadTestDictionary('fr');
    expect(d.lookup('animal', 'éléphant').kind, MatchKind.exact);
    expect(d.lookup('animal', 'Chats').kind, MatchKind.exact);
    final typo = d.lookup('animal', 'Hipopotame');
    expect(typo.kind, MatchKind.typo);
    expect(typo.canonical, 'Hippopotame');
    expect(d.lookup('animal', 'Chaise').kind, MatchKind.unknown);
    expect(d.lookup('country', 'bresil').kind, MatchKind.exact);
  });

  test('surname alone is accepted for people', () {
    final d = loadTestDictionary('fr');
    expect(d.lookup('celebrity', 'Einstein').accepted, isTrue);
    expect(d.lookup('footballer', 'Mbappe').accepted, isTrue);
    // Aliases are listed under the surname letter.
    expect(d.wordsFor('celebrity', 'E'), contains('Einstein'));
  });

  test('category names follow the language', () {
    expect(loadTestDictionary('fr').nameOf('country'), 'Pays');
    expect(loadTestDictionary('en').nameOf('country'), 'Country');
    expect(loadTestDictionary('es').nameOf('brand'), 'Marca');
    expect(loadTestDictionary('pt').nameOf('job'), 'Profissão');
  });
}
