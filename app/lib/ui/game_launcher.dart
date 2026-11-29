import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/dictionary.dart';
import '../models/game_mode.dart';
import '../state/settings_controller.dart';
import 'helpers.dart';
import 'screens/game_screen.dart';
import 'screens/setup_wizard_screen.dart';

BotDifficulty difficultyFromName(String name) =>
    BotDifficulty.values.asNameMap()[name] ?? BotDifficulty.medium;

/// Builds the config of today's challenge: same letter and categories for
/// every player of the same language.
GameConfig dailyConfig(Dictionary dictionary, DateTime day) {
  final seed = day.year * 10000 + day.month * 100 + day.day;
  final random = Random(seed);
  final pool =
      dictionary.categories
          .where((c) => dictionary.wordCount(c.id) > 0)
          .map((c) => c.id)
          .toList()
        ..shuffle(random);
  return GameConfig(
    mode: GameMode.daily,
    categoryIds: pool.take(6).toList(),
    roundSeconds: 90,
    rounds: 1,
    botCount: 0,
    difficulty: BotDifficulty.medium,
    letters: allLetters.where((l) => !hardLetters.contains(l)).toList(),
    seed: seed,
  );
}

Future<void> openGame(BuildContext context, GameConfig config) async {
  final dictionary = await context.loadDictionary();
  if (!context.mounted) return;
  await Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      builder: (_) => GameScreen(config: config, dictionary: dictionary),
    ),
  );
}

/// Entry point of every mode from the home screen.
Future<void> launchMode(
  BuildContext context,
  GameMode mode, {
  bool quick = false,
}) async {
  final settings = context.read<SettingsController>();
  if (mode == GameMode.daily) {
    final dictionary = await context.loadDictionary();
    if (!context.mounted) return;
    return openGame(context, dailyConfig(dictionary, DateTime.now()));
  }
  if (quick) {
    final dictionary = await context.loadDictionary();
    if (!context.mounted) return;
    final available = dictionary.categories.map((c) => c.id).toSet();
    final cats = settings.selectedCategories
        .where((c) => available.contains(c) || c.startsWith('custom:'))
        .toList();
    return openGame(
      context,
      GameConfig(
        mode: GameMode.classic,
        categoryIds: cats.length >= 3 ? cats : [...defaultCategoryIds],
        roundSeconds: settings.roundSeconds,
        rounds: settings.rounds,
        botCount: 3,
        difficulty: difficultyFromName(settings.difficulty),
        letters: settings.letters,
      ),
    );
  }
  await Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(builder: (_) => SetupWizardScreen(mode: mode)),
  );
}
