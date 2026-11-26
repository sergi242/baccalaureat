import 'package:flutter_test/flutter_test.dart';
import 'package:petit_bac/game/game_controller.dart';
import 'package:petit_bac/models/game_mode.dart';
import 'package:petit_bac/state/profile_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('records games, xp, trophies and persists them', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final p = ProfileController(prefs)..setIdentity(pseudo: 'Léa');
    final (xp, trophies) = p.record(
      GameSummary(
        mode: GameMode.classic,
        score: 120,
        rank: 1,
        playerCount: 4,
        rounds: 3,
        validWords: 18,
        uniqueWords: 12,
        perfectRounds: 1,
        stopsFirst: 1,
        survivedRounds: 0,
      ),
    );
    expect(xp, 20 + 60 + 50);
    expect(
      trophies,
      containsAll([
        Trophy.firstGame,
        Trophy.firstWin,
        Trophy.perfectRound,
        Trophy.speedy,
      ]),
    );
    expect(p.level, 2);

    final reloaded = ProfileController(prefs);
    expect(reloaded.pseudo, 'Léa');
    expect(reloaded.wins, 1);
    expect(reloaded.history.single.score, 120);
    expect(reloaded.trophies, p.trophies);
  });

  test('level curve', () {
    expect(ProfileController.xpForLevel(1), 0);
    expect(ProfileController.xpForLevel(2), 100);
    expect(ProfileController.xpForLevel(3), 300);
  });
}
