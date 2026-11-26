/// Text helpers used to compare player answers.
///
/// Answers are compared on a normalized "key": lower case, no accents,
/// no punctuation and no spaces. "L'Oréal", "loreal" and "L Oreal" all
/// share the same key.
library;

const Map<String, String> _diacritics = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ã': 'a',
  'ä': 'a',
  'å': 'a',
  'ā': 'a',
  'ç': 'c',
  'ć': 'c',
  'č': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ē': 'e',
  'ę': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ī': 'i',
  'ñ': 'n',
  'ń': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'õ': 'o',
  'ö': 'o',
  'ø': 'o',
  'ō': 'o',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ū': 'u',
  'ý': 'y',
  'ÿ': 'y',
  'š': 's',
  'ś': 's',
  'ß': 'ss',
  'ž': 'z',
  'ź': 'z',
  'ż': 'z',
  'œ': 'oe',
  'æ': 'ae',
};

/// Lower case, accents removed, every non letter/digit turned into a space,
/// spaces collapsed.
String normalizeText(String input) {
  final lower = input.toLowerCase().trim();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    final mapped = _diacritics[ch] ?? ch;
    for (final c in mapped.codeUnits) {
      final isLetter = c >= 97 && c <= 122;
      final isDigit = c >= 48 && c <= 57;
      buffer.write(isLetter || isDigit ? String.fromCharCode(c) : ' ');
    }
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Comparison key: normalized text without any space.
String answerKey(String input) => normalizeText(input).replaceAll(' ', '');

/// First comparable letter of an answer, upper case, or null if none.
String? firstLetter(String input) {
  final key = answerKey(input);
  if (key.isEmpty) return null;
  return key[0].toUpperCase();
}

bool startsWithLetter(String input, String letter) =>
    firstLetter(input) == letter.toUpperCase();

/// Levenshtein distance, stopping early once [max] is exceeded.
/// Returns `max + 1` when the distance is larger than [max].
int boundedLevenshtein(String a, String b, int max) {
  if ((a.length - b.length).abs() > max) return max + 1;
  var previous = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final current = List<int>.filled(b.length + 1, 0);
    current[0] = i;
    var rowMin = current[0];
    for (var j = 1; j <= b.length; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      current[j] = [
        previous[j] + 1,
        current[j - 1] + 1,
        previous[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
      if (current[j] < rowMin) rowMin = current[j];
    }
    if (rowMin > max) return max + 1;
    previous = current;
  }
  return previous[b.length];
}

/// Typo tolerance allowed for a key of this length.
int typoTolerance(int length) {
  if (length >= 8) return 2;
  if (length >= 4) return 1;
  return 0;
}
