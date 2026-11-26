// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Petit Bac';

  @override
  String get tagline => 'The word race game';

  @override
  String get welcomeTitle => 'Welcome!';

  @override
  String get choosePseudo => 'Pick a nickname';

  @override
  String get pseudoHint => 'Nickname';

  @override
  String get chooseAvatar => 'Pick an avatar';

  @override
  String get letsGo => 'Let\'s go!';

  @override
  String get navHome => 'Home';

  @override
  String get navRanking => 'Ranking';

  @override
  String get navProfile => 'Profile';

  @override
  String get navSettings => 'Settings';

  @override
  String hello(String name) {
    return 'Hi $name 👋';
  }

  @override
  String levelShort(int level) {
    return 'Lvl $level';
  }

  @override
  String xpProgress(int xp, int next) {
    return '$xp / $next XP';
  }

  @override
  String get quickPlay => 'Play';

  @override
  String get quickPlaySub => 'Quick game against 3 AI players';

  @override
  String get gameModes => 'Game modes';

  @override
  String get onlineSection => 'Online';

  @override
  String get modeClassic => 'Classic';

  @override
  String get modeClassicDesc => 'You against 1 to 5 AI players';

  @override
  String get modeDuel => 'Duel';

  @override
  String get modeDuelDesc => 'One on one, best wins';

  @override
  String get modeRoyale => 'Battle Royale';

  @override
  String get modeRoyaleDesc => 'Last place is knocked out every round';

  @override
  String get modeSurvival => 'Survival';

  @override
  String get modeSurvivalDesc => 'No mistakes allowed, the clock gets shorter';

  @override
  String get modeDaily => 'Daily challenge';

  @override
  String get modeDailyDesc => 'Same letter and categories for everyone';

  @override
  String dailyDone(int score) {
    return 'Done today: $score pts';
  }

  @override
  String get createRoom => 'Create a private game';

  @override
  String get joinRoom => 'Join with a code';

  @override
  String get playStrangers => 'Play against strangers';

  @override
  String get teamMode => 'Teams';

  @override
  String get tournament => 'Tournament';

  @override
  String get comingSoon => 'Soon';

  @override
  String get onlineSoonTitle => 'Online multiplayer';

  @override
  String get onlineSoonBody =>
      'Online games with friends are coming soon. Meanwhile, train against the AI!';

  @override
  String get ok => 'OK';

  @override
  String get setupTitle => 'Game setup';

  @override
  String get categories => 'Categories';

  @override
  String categoriesCount(int count) {
    return '$count selected';
  }

  @override
  String get addCategory => 'Create a category';

  @override
  String get customCategoryHint => 'E.g. Musical instrument';

  @override
  String get customCategoryNote =>
      'Custom categories are not in the dictionary: contest your answers to validate them.';

  @override
  String get add => 'Add';

  @override
  String get cancel => 'Cancel';

  @override
  String get timer => 'Timer';

  @override
  String seconds(int count) {
    return '$count s';
  }

  @override
  String get roundsLabel => 'Rounds';

  @override
  String get opponents => 'AI opponents';

  @override
  String get difficulty => 'Difficulty';

  @override
  String get diffEasy => 'Easy';

  @override
  String get diffMedium => 'Medium';

  @override
  String get diffHard => 'Hard';

  @override
  String get hardLetters => 'Exclude K, Q, W, X, Y, Z';

  @override
  String get startGame => 'Start game';

  @override
  String get minCategories => 'Pick at least 3 categories';

  @override
  String roundOf(int current, int total) {
    return 'Round $current/$total';
  }

  @override
  String roundN(int current) {
    return 'Round $current';
  }

  @override
  String get drawingLetter => 'Drawing the letter…';

  @override
  String get theLetterIs => 'The letter is';

  @override
  String get stop => 'STOP';

  @override
  String get fillAll => 'Fill every box to call STOP';

  @override
  String saidStop(String name) {
    return '$name called STOP!';
  }

  @override
  String get youSaidStop => 'You called STOP!';

  @override
  String get timeUp => 'Time\'s up!';

  @override
  String botFinished(String name) {
    return '$name is done';
  }

  @override
  String get roundResults => 'Round results';

  @override
  String get statusUnique => 'Unique';

  @override
  String get statusShared => 'Duplicate';

  @override
  String get statusEmpty => 'Empty';

  @override
  String get statusWrongLetter => 'Wrong letter';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get contest => 'Contest';

  @override
  String get contested => 'Accepted after contest';

  @override
  String correctedTo(String word) {
    return 'Corrected: $word';
  }

  @override
  String get roundRanking => 'Round';

  @override
  String get overall => 'Total';

  @override
  String points(int count) {
    return '$count pts';
  }

  @override
  String get nextRound => 'Next round';

  @override
  String get seeResults => 'See results';

  @override
  String willBeEliminated(String name) {
    return '$name will be knocked out';
  }

  @override
  String get youWillBeEliminated => 'You\'re last: knocked out!';

  @override
  String get survivalFailed => 'One mistake… survival ends here.';

  @override
  String get survivalOk => 'Flawless! Next round, less time.';

  @override
  String get gameOver => 'Game over';

  @override
  String get victory => 'Victory!';

  @override
  String rankLabel(int rank, int total) {
    return 'Place $rank of $total';
  }

  @override
  String survivedRounds(int count) {
    return '$count rounds survived';
  }

  @override
  String xpGained(int count) {
    return '+$count XP';
  }

  @override
  String get newTrophies => 'New trophies';

  @override
  String get playAgain => 'Play again';

  @override
  String get backHome => 'Home';

  @override
  String get quitTitle => 'Leave the game?';

  @override
  String get quitBody => 'Your progress will be lost.';

  @override
  String get quit => 'Leave';

  @override
  String get othersAnswers => 'Other answers';

  @override
  String get stats => 'Statistics';

  @override
  String get statGames => 'Games';

  @override
  String get statWins => 'Wins';

  @override
  String get statWinRate => 'Win rate';

  @override
  String get statPoints => 'Total points';

  @override
  String get statBest => 'Best score';

  @override
  String get statWords => 'Valid words';

  @override
  String get statUnique => 'Unique words';

  @override
  String get statSurvival => 'Survival record';

  @override
  String get history => 'History';

  @override
  String get noHistory => 'No games yet. Jump in!';

  @override
  String get trophiesTitle => 'Trophies';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get save => 'Save';

  @override
  String get personalRecords => 'Personal records';

  @override
  String get globalSoon =>
      'World, country and season rankings: coming online soon';

  @override
  String get language => 'Language';

  @override
  String get languageNote => 'The language also selects the game dictionary.';

  @override
  String get systemLanguage => 'Phone language';

  @override
  String get sound => 'Sounds';

  @override
  String get vibrations => 'Vibrations';

  @override
  String get scoringRules => 'Scoring';

  @override
  String get ruleUnique => 'Correct and unique answer';

  @override
  String get ruleShared => 'Same answer as another player';

  @override
  String get ruleInvalid => 'Wrong or empty answer';

  @override
  String get ruleContest => 'Contested and accepted answer';

  @override
  String get about => 'About';

  @override
  String get aboutBody =>
      'Built-in dictionary with typo correction. Version 1.0';

  @override
  String get resetProgress => 'Reset';

  @override
  String get trophyFirstGame => 'First game';

  @override
  String get trophyFirstWin => 'First win';

  @override
  String get trophyTenWins => '10 wins';

  @override
  String get trophyHundredWords => '100 valid words';

  @override
  String get trophyPerfectRound => 'Perfect round';

  @override
  String get trophySpeedy => 'Lightning fast';

  @override
  String get trophySurvivor5 => 'Survivor: 5 rounds';

  @override
  String get trophySurvivor10 => 'Survivor: 10 rounds';

  @override
  String get trophyRoyaleWin => 'Battle Royale champion';

  @override
  String get trophyLevel5 => 'Level 5';

  @override
  String get trophyDailyPlayer => 'Daily challenge done';

  @override
  String get dailyAlreadyPlayed =>
      'Already played today. Replay to beat your score.';
}
