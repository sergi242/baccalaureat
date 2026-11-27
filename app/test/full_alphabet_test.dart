import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:petit_bac/game/game_controller.dart';
import 'package:petit_bac/models/game_mode.dart';
import 'package:petit_bac/state/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_helpers.dart';

void main() {
  test('full game plays the 26 letters once each', () {
    final d = loadTestDictionary('fr');
    final g = GameController(
      config: const GameConfig(
        mode: GameMode.classic,
        categoryIds: ['animal', 'country', 'custom:Truc'],
        roundSeconds: 60,
        rounds: 26,
        botCount: 1,
        difficulty: BotDifficulty.easy,
        letters: allLetters,
        fullAlphabet: true,
      ),
      dictionary: d,
      humanName: 'Moi',
      humanAvatar: 'p04',
      random: Random(1),
    );
    final letters = <String>[];
    g.drawLetter();
    while (g.phase != GamePhase.gameOver) {
      letters.add(g.letter);
      g.beginRound();
      while (g.phase == GamePhase.playing) {
        g.tick();
      }
      g.continueGame();
    }
    expect(letters.length, 26);
    expect(letters.toSet(), allLetters.toSet());
    g.dispose();
  });

  test(
    'accepted contests are learned by the dictionary and the settings',
    () async {
      SharedPreferences.setMockInitialValues({});
      final settings = SettingsController(
        await SharedPreferences.getInstance(),
      );
      final d = loadTestDictionary('fr');
      final g = GameController(
        config: const GameConfig(
          mode: GameMode.classic,
          categoryIds: ['animal', 'country', 'custom:Instrument'],
          roundSeconds: 60,
          rounds: 1,
          botCount: 0,
          difficulty: BotDifficulty.easy,
          letters: ['P'],
        ),
        dictionary: d,
        humanName: 'Moi',
        humanAvatar: 'p04',
        onLearn: (cat, w) => settings.learn('fr', cat, w),
      )..drawLetter();
      g.beginRound();
      g.setAnswer('animal', 'Panda');
      g.setAnswer('country', 'Pérou');
      g.setAnswer('custom:Instrument', 'Piano');
      g.stop();
      expect(g.me.total, 20);
      g.contest('custom:Instrument');
      expect(g.me.total, 30);
      expect(d.wordsFor('custom:Instrument', 'P'), ['Piano']);
      expect(settings.learnedWords['fr']!['custom:Instrument'], ['Piano']);

      settings.addCustomCategory('Instrument');
      expect(settings.selectedCategories, contains('custom:Instrument'));
      final reloaded = SettingsController(
        await SharedPreferences.getInstance(),
      );
      expect(reloaded.learnedCount('fr', 'custom:Instrument'), 1);
      expect(reloaded.customCategories, ['Instrument']);
      reloaded.removeCustomCategory('Instrument');
      expect(reloaded.customCategories, isEmpty);
      g.dispose();
    },
  );
}
