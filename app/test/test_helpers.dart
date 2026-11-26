import 'dart:io';

import 'package:petit_bac/data/dictionary.dart';

/// Loads a dictionary straight from the asset files.
Dictionary loadTestDictionary(String lang) => Dictionary.fromJson(
  lang,
  File('assets/dict/$lang.json').readAsStringSync(),
  File('assets/dict/common.json').readAsStringSync(),
);
