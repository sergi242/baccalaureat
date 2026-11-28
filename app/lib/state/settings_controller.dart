import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/dictionary.dart';

const hardLetters = ['K', 'Q', 'W', 'X', 'Y', 'Z'];
const allLetters = [
  'A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', //
  'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W', 'X', 'Y', 'Z',
];

class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs) {
    final raw = _prefs.getString(_key);
    if (raw != null) {
      try {
        _read(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // Corrupt settings: keep defaults.
      }
    }
  }

  static const _key = 'settings.v1';
  final SharedPreferences _prefs;

  /// Null follows the phone language.
  String? languageCode;
  bool sound = true;
  bool haptics = true;

  /// Technologies used by the Duel Room (nearby play).
  bool nearbyWifi = true;
  bool nearbyBluetooth = true;
  bool excludeHardLetters = true;
  int roundSeconds = 90;
  int rounds = 5;
  int botCount = 3;
  String difficulty = 'medium';
  List<String> selectedCategories = [...defaultCategoryIds];
  List<String> customCategories = [];

  /// Words accepted by contest, by language then category.
  Map<String, Map<String, List<String>>> learnedWords = {};

  /// Online server, e.g. https://petitbac.example.com. Empty: default.
  String serverUrl = '';

  /// Remembers an accepted answer for the next games of this language.
  void learn(String language, String categoryId, String word) {
    final words = learnedWords
        .putIfAbsent(language, () => {})
        .putIfAbsent(categoryId, () => []);
    if (words.any((w) => w.toLowerCase() == word.trim().toLowerCase())) return;
    update((s) => words.add(word.trim()));
  }

  int learnedCount(String language, String categoryId) =>
      learnedWords[language]?[categoryId]?.length ?? 0;

  void addCustomCategory(String name) {
    final n = name.trim();
    if (n.isEmpty || customCategories.contains(n)) return;
    update((s) {
      s.customCategories = [...customCategories, n];
      s.selectedCategories = [...selectedCategories, 'custom:$n'];
    });
  }

  void removeCustomCategory(String name) => update((s) {
    s.customCategories = [...customCategories]..remove(name);
    s.selectedCategories = [...selectedCategories]..remove('custom:$name');
  });

  List<String> get letters => excludeHardLetters
      ? allLetters.where((l) => !hardLetters.contains(l)).toList()
      : allLetters;

  void _read(Map<String, dynamic> j) {
    languageCode = j['languageCode'] as String?;
    sound = j['sound'] as bool? ?? sound;
    haptics = j['haptics'] as bool? ?? haptics;
    nearbyWifi = j['nearbyWifi'] as bool? ?? nearbyWifi;
    nearbyBluetooth = j['nearbyBluetooth'] as bool? ?? nearbyBluetooth;
    excludeHardLetters = j['excludeHardLetters'] as bool? ?? excludeHardLetters;
    roundSeconds = j['roundSeconds'] as int? ?? roundSeconds;
    rounds = j['rounds'] as int? ?? rounds;
    botCount = j['botCount'] as int? ?? botCount;
    difficulty = j['difficulty'] as String? ?? difficulty;
    selectedCategories =
        (j['selectedCategories'] as List?)?.cast<String>() ??
        selectedCategories;
    customCategories =
        (j['customCategories'] as List?)?.cast<String>() ?? customCategories;
    serverUrl = j['serverUrl'] as String? ?? serverUrl;
    final learned = j['learnedWords'] as Map<String, dynamic>? ?? {};
    learnedWords = {
      for (final lang in learned.entries)
        lang.key: {
          for (final cat in (lang.value as Map<String, dynamic>).entries)
            cat.key: (cat.value as List).cast<String>(),
        },
    };
  }

  Map<String, dynamic> _toJson() => {
    'languageCode': languageCode,
    'sound': sound,
    'haptics': haptics,
    'nearbyWifi': nearbyWifi,
    'nearbyBluetooth': nearbyBluetooth,
    'excludeHardLetters': excludeHardLetters,
    'roundSeconds': roundSeconds,
    'rounds': rounds,
    'botCount': botCount,
    'difficulty': difficulty,
    'selectedCategories': selectedCategories,
    'customCategories': customCategories,
    'learnedWords': learnedWords,
    'serverUrl': serverUrl,
  };

  /// Applies [change] then saves and notifies.
  void update(void Function(SettingsController s) change) {
    change(this);
    _prefs.setString(_key, jsonEncode(_toJson()));
    notifyListeners();
  }
}
