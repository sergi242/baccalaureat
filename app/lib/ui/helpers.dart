import 'package:material_ui/material_ui.dart';

import '../data/dictionary.dart';
import '../l10n/app_localizations.dart';
import '../models/game_mode.dart';

import 'package:provider/provider.dart';

import '../state/profile_controller.dart';
import '../state/settings_controller.dart';
import 'theme/app_theme.dart';

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Language of the dictionary used for games: the app language.
  String get gameLanguage => Localizations.localeOf(this).languageCode;

  /// Dictionary of the game language, with the words this player taught it.
  Future<Dictionary> loadDictionary() async {
    final settings = read<SettingsController>();
    final dictionary = await Dictionary.load(gameLanguage);
    settings.learnedWords[dictionary.language]?.forEach((cat, words) {
      for (final w in words) {
        dictionary.addWord(cat, w);
      }
    });
    return dictionary;
  }
}

extension GameModeUi on GameMode {
  String title(AppLocalizations l) => switch (this) {
    GameMode.classic => l.modeClassic,
    GameMode.duel => l.modeDuel,
    GameMode.battleRoyale => l.modeRoyale,
    GameMode.survival => l.modeSurvival,
    GameMode.daily => l.modeDaily,
    GameMode.online => l.modeOnline,
    GameMode.nearby => l.modeNearby,
  };

  String description(AppLocalizations l) => switch (this) {
    GameMode.classic => l.modeClassicDesc,
    GameMode.duel => l.modeDuelDesc,
    GameMode.battleRoyale => l.modeRoyaleDesc,
    GameMode.survival => l.modeSurvivalDesc,
    GameMode.daily => l.modeDailyDesc,
    GameMode.online => l.modeOnlineDesc,
    GameMode.nearby => l.modeNearbyDesc,
  };

  IconData get icon => switch (this) {
    GameMode.classic => Icons.grid_view_rounded,
    GameMode.duel => Icons.sports_kabaddi_rounded,
    GameMode.battleRoyale => Icons.local_fire_department_rounded,
    GameMode.survival => Icons.shield_rounded,
    GameMode.daily => Icons.today_rounded,
    GameMode.online => Icons.public_rounded,
    GameMode.nearby => Icons.wifi_tethering_rounded,
  };

  /// 3D icon (assets/icons).
  String get icon3d => switch (this) {
    GameMode.classic => 'video_game',
    GameMode.duel => 'boxing_glove',
    GameMode.battleRoyale => 'fire',
    GameMode.survival => 'shield',
    GameMode.daily => 'spiral_calendar',
    GameMode.online => 'globe',
    GameMode.nearby => 'vs_button',
  };

  LinearGradient get gradient => switch (this) {
    GameMode.classic => AppColors.primaryGradient,
    GameMode.duel => AppColors.coolGradient,
    GameMode.battleRoyale => AppColors.redGradient,
    GameMode.survival => AppColors.greenGradient,
    GameMode.daily => AppColors.warmGradient,
    GameMode.online => AppColors.coolGradient,
    GameMode.nearby => AppColors.greenGradient,
  };
}

extension DifficultyUi on BotDifficulty {
  String label(AppLocalizations l) => switch (this) {
    BotDifficulty.easy => l.diffEasy,
    BotDifficulty.medium => l.diffMedium,
    BotDifficulty.hard => l.diffHard,
  };
}

extension TrophyUi on Trophy {
  String label(AppLocalizations l) => switch (this) {
    Trophy.firstGame => l.trophyFirstGame,
    Trophy.firstWin => l.trophyFirstWin,
    Trophy.tenWins => l.trophyTenWins,
    Trophy.hundredWords => l.trophyHundredWords,
    Trophy.perfectRound => l.trophyPerfectRound,
    Trophy.speedy => l.trophySpeedy,
    Trophy.survivor5 => l.trophySurvivor5,
    Trophy.survivor10 => l.trophySurvivor10,
    Trophy.royaleWin => l.trophyRoyaleWin,
    Trophy.level5 => l.trophyLevel5,
    Trophy.dailyPlayer => l.trophyDailyPlayer,
  };
}

extension MissionUi on Mission {
  String label(AppLocalizations l) => switch (kind) {
    MissionKind.play => l.missionPlay(target),
    MissionKind.win => l.missionWin(target),
    MissionKind.validWords => l.missionValid(target),
    MissionKind.uniqueWords => l.missionUnique(target),
    MissionKind.perfectRound => l.missionPerfect,
    MissionKind.stopFirst => l.missionStop(target),
    MissionKind.multiplayer => l.missionMulti,
    MissionKind.survivalRounds => l.missionSurvival(target),
    MissionKind.fullAlphabet => l.missionFull,
  };
}

/// Native names: shown the same whatever the app language.
const languageNames = {
  'fr': 'Français',
  'en': 'English',
  'es': 'Español',
  'pt': 'Português',
};
