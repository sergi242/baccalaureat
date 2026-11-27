import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../core/text_utils.dart';
import '../models/category.dart';

/// Languages that ship with a dictionary.
const supportedGameLanguages = ['fr', 'en', 'es', 'pt'];

/// Display order of built-in categories.
const builtInCategoryOrder = [
  'first_name',
  'last_name',
  'country',
  'city',
  'animal',
  'job',
  'food',
  'fruit',
  'object',
  'brand',
  'celebrity',
  'sport',
  'football_club',
  'footballer',
  'film',
  'series',
  'fictional_character',
  'music',
  'body_part',
  'expression',
];

const defaultCategoryIds = [
  'first_name',
  'country',
  'city',
  'animal',
  'job',
  'fruit',
  'object',
  'brand',
];

const _personCategories = {
  'celebrity',
  'footballer',
  'music',
  'fictional_character',
};

enum MatchKind { exact, typo, unknown }

class DictionaryMatch {
  const DictionaryMatch(this.kind, [this.canonical]);

  final MatchKind kind;

  /// Dictionary spelling of the matched word.
  final String? canonical;

  bool get accepted => kind != MatchKind.unknown;
}

class _Entry {
  _Entry(this.display, this.key);
  final String display;
  final String key;
}

/// Word lists for one language: language specific categories plus the
/// shared proper nouns (brands, people, cities...).
class Dictionary {
  Dictionary._(this.language, this._names, this._byCategory);

  final String language;
  final Map<String, String> _names;

  /// categoryId -> first letter -> entries.
  final Map<String, Map<String, List<_Entry>>> _byCategory;

  static final Map<String, Dictionary> _cache = {};

  static Future<Dictionary> load(String language) async {
    final lang = supportedGameLanguages.contains(language) ? language : 'en';
    final cached = _cache[lang];
    if (cached != null) return cached;
    final langJson = await rootBundle.loadString('assets/dict/$lang.json');
    final commonJson = await rootBundle.loadString('assets/dict/common.json');
    return _cache[lang] = Dictionary.fromJson(lang, langJson, commonJson);
  }

  factory Dictionary.fromJson(
    String language,
    String langJson,
    String commonJson,
  ) {
    final names = <String, String>{};
    final byCategory = <String, Map<String, List<_Entry>>>{};

    void addWords(String id, List<dynamic> words) {
      final index = byCategory.putIfAbsent(id, () => {});
      final seen = <String>{
        for (final list in index.values) ...list.map((e) => e.key),
      };
      void put(String display, String key) {
        if (key.isEmpty || !seen.add(key)) return;
        index
            .putIfAbsent(key[0].toUpperCase(), () => [])
            .add(_Entry(display, key));
      }

      for (final w in words.cast<String>()) {
        put(w, answerKey(w));
        // "Einstein" is enough for "Albert Einstein".
        if (_personCategories.contains(id)) {
          final parts = w.split(' ');
          final last = answerKey(parts.last);
          if (parts.length > 1 && last.length >= 4) put(parts.last, last);
        }
      }
    }

    final lang = jsonDecode(langJson) as Map<String, dynamic>;
    final langCats = lang['categories'] as Map<String, dynamic>;
    langCats.forEach((id, value) {
      final cat = value as Map<String, dynamic>;
      names[id] = cat['name'] as String;
      addWords(id, cat['words'] as List<dynamic>? ?? const []);
    });

    final common = jsonDecode(commonJson) as Map<String, dynamic>;
    final commonCats = common['categories'] as Map<String, dynamic>;
    commonCats.forEach((id, value) {
      final cat = value as Map<String, dynamic>;
      final localized = cat['names'] as Map<String, dynamic>;
      names.putIfAbsent(
        id,
        () => (localized[language] ?? localized['en']) as String,
      );
      addWords(id, cat['words'] as List<dynamic>);
    });

    return Dictionary._(language, names, byCategory);
  }

  /// Built-in categories in display order.
  List<Category> get categories => [
    for (final id in builtInCategoryOrder)
      if (_names.containsKey(id)) Category(id: id, name: _names[id]!),
  ];

  String? nameOf(String categoryId) => _names[categoryId];

  /// Words of a category starting with [letter], in dictionary spelling.
  List<String> wordsFor(String categoryId, String letter) =>
      (_byCategory[categoryId]?[letter.toUpperCase()] ?? const [])
          .map((e) => e.display)
          .toList();

  /// Adds a word accepted by the player (contest) to a category, custom
  /// ones included. Bots can then use it too.
  void addWord(String categoryId, String word) {
    final key = answerKey(word);
    if (key.isEmpty) return;
    final index = _byCategory.putIfAbsent(categoryId, () => {});
    final list = index.putIfAbsent(key[0].toUpperCase(), () => []);
    if (list.any((e) => e.key == key)) return;
    list.add(_Entry(word.trim(), key));
  }

  bool hasWords(String categoryId, String letter) =>
      (_byCategory[categoryId]?[letter.toUpperCase()] ?? const []).isNotEmpty;

  int wordCount(String categoryId) => (_byCategory[categoryId] ?? const {})
      .values
      .fold(0, (sum, list) => sum + list.length);

  /// Looks an answer up, accepting small typos on long enough words.
  DictionaryMatch lookup(String categoryId, String answer) {
    final key = answerKey(answer);
    if (key.isEmpty) return const DictionaryMatch(MatchKind.unknown);
    final entries = _byCategory[categoryId]?[key[0].toUpperCase()];
    if (entries == null) return const DictionaryMatch(MatchKind.unknown);

    for (final e in entries) {
      if (e.key == key) return DictionaryMatch(MatchKind.exact, e.display);
    }
    // Plural or feminine forms: "chats", "boulangère".
    for (final e in entries) {
      if (key.length > 3 &&
          (key == '${e.key}s' ||
              key == '${e.key}x' ||
              key == '${e.key}e' ||
              key == '${e.key}es')) {
        return DictionaryMatch(MatchKind.exact, e.display);
      }
    }
    final tolerance = typoTolerance(key.length);
    if (tolerance == 0) return const DictionaryMatch(MatchKind.unknown);
    _Entry? best;
    var bestDistance = tolerance + 1;
    for (final e in entries) {
      final d = boundedLevenshtein(key, e.key, tolerance);
      if (d < bestDistance) {
        bestDistance = d;
        best = e;
      }
    }
    return best == null
        ? const DictionaryMatch(MatchKind.unknown)
        : DictionaryMatch(MatchKind.typo, best.display);
  }
}
