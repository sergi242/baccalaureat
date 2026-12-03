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
    return 'Hi $name!';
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
  String get fullAlphabet => 'Full game (A → Z)';

  @override
  String get fullAlphabetDesc => '26 rounds, every letter of the alphabet once';

  @override
  String get myCategories => 'My categories';

  @override
  String get myCategoriesNote =>
      'They are added to the grid. Answers accepted by contest are remembered, and the AI uses them afterwards.';

  @override
  String get noCustomCategories => 'No custom category yet.';

  @override
  String learnedCount(int count) {
    return '$count words learned';
  }

  @override
  String get delete => 'Delete';

  @override
  String get onlineConnecting => 'Connecting to the server…';

  @override
  String get onlineError =>
      'Server unreachable. Check your connection or the server address in Settings.';

  @override
  String get retry => 'Retry';

  @override
  String get chooseCountry => 'Your country (for the country ranking)';

  @override
  String get continueLabel => 'Continue';

  @override
  String get roomCodeHint => '6-character code';

  @override
  String get join => 'Join';

  @override
  String get friends => 'Friends';

  @override
  String get leaderboards => 'Rankings';

  @override
  String get teamsToggle => 'Teams (2 vs 2 or more)';

  @override
  String get maxPlayers => 'Max players';

  @override
  String get create => 'Create';

  @override
  String get roomCode => 'Game code';

  @override
  String get codeCopied => 'Code copied!';

  @override
  String playersCount(int count, int max) {
    return '$count/$max players';
  }

  @override
  String get host => 'Host';

  @override
  String get needTwoPlayers => 'At least 2 players needed';

  @override
  String get waitingHost => 'Waiting for the host…';

  @override
  String get publicAutostart => 'Finding players… the game starts by itself.';

  @override
  String get invite => 'Invite';

  @override
  String inviteSent(String name) {
    return 'Invitation sent to $name';
  }

  @override
  String invitationFrom(String name) {
    return '$name invites you to play';
  }

  @override
  String get chat => 'Chat';

  @override
  String get chatHint => 'Write a message…';

  @override
  String get noMessages => 'No messages yet.';

  @override
  String teamN(int current) {
    return 'Team $current';
  }

  @override
  String get waitingAnswers => 'Collecting answers…';

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get contestOpen => 'Contested: vote!';

  @override
  String get contestRejected => 'Word rejected by vote';

  @override
  String votes(int yes, int no) {
    return 'Yes $yes · No $no';
  }

  @override
  String get lbGlobal => 'World';

  @override
  String get lbCountry => 'My country';

  @override
  String get lbSeason => 'Season';

  @override
  String get lbAllTime => 'All time';

  @override
  String yourRank(int rank) {
    return 'Your rank: $rank';
  }

  @override
  String get noEntries => 'Nobody yet. Play an online game!';

  @override
  String winsGames(int wins, int count) {
    return '$wins W · $count games';
  }

  @override
  String get myFriendCode => 'My friend code';

  @override
  String get addFriend => 'Add a friend';

  @override
  String get friendCodeHint => 'Your friend\'s code';

  @override
  String get requests => 'Requests';

  @override
  String get pendingSent => 'Pending';

  @override
  String versus(int count, int wins, int losses) {
    return '$count games together · $wins W – $losses L';
  }

  @override
  String get noFriends => 'Add your friends with their friend code.';

  @override
  String get friendAdded => 'Request sent!';

  @override
  String get serverUrl => 'Online server';

  @override
  String get errGameStarted => 'The game has already started.';

  @override
  String get errRoomFull => 'This room is full.';

  @override
  String get errNotFound => 'Code not found.';

  @override
  String get errGeneric => 'Oops, something went wrong. Try again.';

  @override
  String playerJoined(String name) {
    return '$name joined';
  }

  @override
  String playerLeft(String name) {
    return '$name left';
  }

  @override
  String get leaveRoom => 'Leave room';

  @override
  String teamWins(int current) {
    return 'Team $current wins!';
  }

  @override
  String get onlineGame => 'Online game';

  @override
  String get submittedWaiting => 'Answers sent. Waiting for the others…';

  @override
  String get modeOnline => 'Online';

  @override
  String get modeOnlineDesc => 'Game against real players';

  @override
  String get modeNearby => 'Nearby';

  @override
  String get modeNearbyDesc => 'Game with people around you';

  @override
  String get duelRoom => 'Duel Room';

  @override
  String get duelRoomDesc => 'Play with people around you, no internet needed';

  @override
  String get nearbySearching => 'Looking for players around you…';

  @override
  String get nearbyHint =>
      'Join the same Wi-Fi, or connect to one phone\'s hotspot. No internet needed.';

  @override
  String get hostRoom => 'Host a room here';

  @override
  String get joinByIp => 'Join by address';

  @override
  String get ipHint => 'Address (e.g. 192.168.1.20)';

  @override
  String yourAddress(String ip) {
    return 'This room\'s address: $ip';
  }

  @override
  String get nearbyUnsupported => 'Nearby play is not available here.';

  @override
  String get tapToJoin => 'Tap a room to join it';

  @override
  String get you => 'You';

  @override
  String get vs => 'Vs.';

  @override
  String get challenges => 'Challenges';

  @override
  String get dailyMissions => 'Today\'s missions';

  @override
  String missionPlay(int count) {
    return 'Play $count games';
  }

  @override
  String missionWin(int count) {
    return 'Win $count game';
  }

  @override
  String missionValid(int count) {
    return 'Find $count valid words';
  }

  @override
  String missionUnique(int count) {
    return 'Find $count unique words';
  }

  @override
  String get missionPerfect => 'Play a perfect round';

  @override
  String missionStop(int count) {
    return 'Call STOP first $count times';
  }

  @override
  String get missionMulti => 'Play an online or nearby game';

  @override
  String missionSurvival(int count) {
    return 'Survive $count rounds in Survival';
  }

  @override
  String get missionFull => 'Finish a full A → Z game';

  @override
  String get claim => 'Claim';

  @override
  String get claimed => 'Claimed';

  @override
  String get onlineDaily => 'Ranked daily challenge';

  @override
  String get onlineDailyDesc =>
      'Same letter for players worldwide. One try, ranking by country.';

  @override
  String dailyPlayers(int count) {
    return '$count players today';
  }

  @override
  String get playNow => 'Play now';

  @override
  String yourScore(int score) {
    return 'Your score: $score pts';
  }

  @override
  String get dailyRules => '10 pts per right answer + 1 pt per second left';

  @override
  String get lbCountries => 'Countries';

  @override
  String get lbToday => 'Daily challenge';

  @override
  String playersN(int count) {
    return '$count players';
  }

  @override
  String get seeRanking => 'See the ranking';

  @override
  String get send => 'Send';

  @override
  String get localGame => 'Local game';

  @override
  String get soloDaily => 'Solo daily challenge';

  @override
  String get bracket => 'Bracket';

  @override
  String get tournaments => 'Tournaments';

  @override
  String get createTournament => 'Create a tournament';

  @override
  String get joinTournament => 'Join with a code';

  @override
  String get tournamentName => 'Tournament name';

  @override
  String get tournamentRules =>
      'Single elimination, 1 vs 1. Each match is 3 rounds. Tie: sudden-death round, then the better seed.';

  @override
  String get tournamentCode => 'Tournament code';

  @override
  String get tournamentStart => 'Start the tournament';

  @override
  String get needThreePlayers => 'At least 3 players needed';

  @override
  String get errTournamentStarted => 'This tournament has already started.';

  @override
  String get errTournamentFull => 'This tournament is full.';

  @override
  String get tournamentRegistering => 'Registration open';

  @override
  String get tournamentRunning => 'In progress';

  @override
  String get tournamentFinished => 'Finished';

  @override
  String get noTournaments => 'No tournament yet. Create one!';

  @override
  String get roundFinal => 'Final';

  @override
  String get roundSemi => 'Semi-finals';

  @override
  String get roundQuarter => 'Quarter-finals';

  @override
  String roundNumber(int current) {
    return 'Round $current';
  }

  @override
  String get matchReady => 'Your match is ready!';

  @override
  String get playMatch => 'Play the match';

  @override
  String matchDeadline(int count) {
    return 'Join within $count s or you forfeit';
  }

  @override
  String get matchWaiting => 'Waiting for your opponent…';

  @override
  String get matchPending => 'Upcoming';

  @override
  String youAreEliminated(int current) {
    return 'Knocked out in round $current';
  }

  @override
  String get youAreChampion => 'You are the champion!';

  @override
  String championName(String name) {
    return 'Champion: $name';
  }

  @override
  String get resultBye => 'Bye';

  @override
  String get resultForfeit => 'Forfeit';

  @override
  String get resultWalkover => 'No-show';

  @override
  String get resultTiebreak => 'Tiebreak';

  @override
  String seedN(int current) {
    return 'Seed $current';
  }

  @override
  String get backToBracket => 'Back to the bracket';

  @override
  String nextRoundAuto(int count) {
    return 'Next round in $count s';
  }

  @override
  String get suddenDeath => 'Sudden death';

  @override
  String get tournamentMatch => 'Tournament match';

  @override
  String get leaveTournament => 'Leave the tournament';

  @override
  String get tournamentMatchLoser =>
      'Too bad! You can follow the rest of the bracket.';

  @override
  String pushInvite(String name) {
    return '$name invites you to play';
  }

  @override
  String get nearbyWifi => 'Wi-Fi';

  @override
  String get nearbyBluetooth => 'Bluetooth';

  @override
  String get nearbyTechHint =>
      'Wi-Fi: all phones on the same network or hotspot. Bluetooth: no network, Android with Android and iPhone with iPhone.';

  @override
  String get bluetoothPermission =>
      'Allow Bluetooth and nearby devices to play without a network.';

  @override
  String get bluetoothFailed =>
      'Bluetooth unavailable (off, permission refused, or no Google services). Wi-Fi stays on.';

  @override
  String hostingOn(String tech) {
    return 'Room visible on $tech';
  }

  @override
  String get navPlay => 'Play';

  @override
  String get navCommunity => 'Community';

  @override
  String get navTournaments => 'Tournaments';

  @override
  String get navChallenges => 'Challenges';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabTrophies => 'Trophies';

  @override
  String get tabHistory => 'History';

  @override
  String get tabMissions => 'Missions';

  @override
  String get tabDaily => 'Daily';

  @override
  String get tabRankings => 'Rankings';

  @override
  String get tabFriends => 'Friends';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSound => 'Sounds and vibrations';

  @override
  String get settingsServer => 'Online server';

  @override
  String get settingsAbout => 'Scoring and about';

  @override
  String get playModes => 'Game modes';

  @override
  String get onlineHubTitle => 'Play online';

  @override
  String get onlineHubStrangers => 'Against strangers';

  @override
  String get onlineHubStrangersDesc => 'We find you a game right away';

  @override
  String get onlineHubPrivate => 'Private room';

  @override
  String get onlineHubPrivateDesc => 'Create your game and invite friends';

  @override
  String get onlineHubJoin => 'Join with a code';

  @override
  String get onlineHubJoinDesc => 'You got a 6-character code';

  @override
  String get onlineHubTeams => 'In teams';

  @override
  String get onlineHubTeamsDesc => '2 teams, points add up';

  @override
  String get wizPrevious => 'Back';

  @override
  String get wizContinue => 'Continue';

  @override
  String wizStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get wizRecap => 'Summary';

  @override
  String get wizRecapIntro => 'Check before you start.';

  @override
  String get wizCategoriesQ => 'Which categories?';

  @override
  String get wizCategoriesHint => 'Pick a pack or build your own.';

  @override
  String get wizRulesQ => 'The rules';

  @override
  String get wizOpponentsQ => 'Against whom?';

  @override
  String get wizTypeQ => 'Which kind of game?';

  @override
  String get wizNameQ => 'What is your tournament called?';

  @override
  String get wizSizeQ => 'How many players?';

  @override
  String get wizPseudoQ => 'What\'s your name?';

  @override
  String get wizAvatarQ => 'Pick your avatar';

  @override
  String get wizReadyQ => 'All set!';

  @override
  String get wizTimerQ => 'How long per round?';

  @override
  String get wizRoundsQ => 'How many rounds?';

  @override
  String get wizOpponentsHint => 'The AI plays at your level.';

  @override
  String get presetClassic => 'Classic';

  @override
  String get presetTravel => 'Travel';

  @override
  String get presetPop => 'Pop culture';

  @override
  String get presetSport => 'Sports';

  @override
  String get presetExpress => 'Express';

  @override
  String get presetCustom => 'Custom';

  @override
  String get typeClassicDesc => 'Every player for themselves';

  @override
  String get typeTeamsDesc => '2 teams, points add up';

  @override
  String get continueSetup => 'Pick up where you left off?';

  @override
  String get loading => 'Loading…';

  @override
  String get needOnline => 'Connect to the server to use this section.';

  @override
  String get connect => 'Connect';

  @override
  String get noHistoryAction => 'Start a game';

  @override
  String get noFriendsAction => 'Add a friend';

  @override
  String get noTournamentsAction => 'Create a tournament';

  @override
  String get noEntriesAction => 'Play online';

  @override
  String get tournamentLeaveConfirm => 'Leave this tournament?';

  @override
  String get profileSetup => 'Set up my profile';

  @override
  String get wizModeTeams => 'Teams';

  @override
  String get wizModeSolo => 'Solo';

  @override
  String get dailyAlreadyPlayed =>
      'Already played today. Replay to beat your score.';

  @override
  String get messages => 'Messages';

  @override
  String get friendsMenu => 'Friends';

  @override
  String get newMessage => 'New message';

  @override
  String get pickFriend => 'Pick a friend';

  @override
  String get noConversations => 'No conversations yet';

  @override
  String get noConversationsHint =>
      'Find a player by nickname to start chatting.';

  @override
  String get noMessagesYet => 'Say hello!';

  @override
  String get typeMessage => 'Type a message…';

  @override
  String get voiceMessage => 'Voice message';

  @override
  String get recordingTitle => 'Recording…';

  @override
  String get recordingHint => 'Tap the mic to send, the bin to cancel.';

  @override
  String get micPermission => 'Allow the microphone to send voice messages.';

  @override
  String get sendFailed => 'Message not sent. Try again.';

  @override
  String get voiceUnavailable => 'Voice messages are not available here.';

  @override
  String get notFriendsChat => 'Only friends can message you.';

  @override
  String get addFriendsFirst => 'Add friends to chat with them.';

  @override
  String get addFriendsAction => 'Add friends';

  @override
  String get wizCountryQ => 'Which country are you from?';

  @override
  String get wizCountryHint => 'Your flag shows in the country rankings.';

  @override
  String get searchCountry => 'Search a country';

  @override
  String get changeCountry => 'Change country';

  @override
  String get noCountryFound => 'No country found';

  @override
  String get yourCountry => 'Your country';

  @override
  String get searchPlayer => 'Find a player';

  @override
  String get searchPlayerHint => 'Player nickname (2 letters minimum)';

  @override
  String get noPlayerFound => 'No player found';

  @override
  String get yourFriends => 'Your friends';

  @override
  String get writeTo => 'Message';

  @override
  String get findByNickname => 'Find by nickname';

  @override
  String get orFriendCode => 'Or with a friend code';

  @override
  String get sendRequest => 'Add as friend';

  @override
  String get requestSent => 'Request sent';

  @override
  String get noRequests => 'No pending requests.';

  @override
  String get tabRequests => 'Requests';

  @override
  String get tabAdd => 'Add';

  @override
  String get lbWeek => 'Week';

  @override
  String get lbMonth => 'Month';

  @override
  String get lbYear => 'Year';

  @override
  String get photoTitle => 'My photo';

  @override
  String get photoGallery => 'Gallery';

  @override
  String get photoCamera => 'Camera';

  @override
  String get photoFailed => 'Photo not uploaded. Try again.';

  @override
  String get faceToFace => 'Head to head';

  @override
  String get faceToFaceEmpty =>
      'Play online to see your duels against other players.';

  @override
  String headToHeadLine(int games, int wins, int losses) {
    return '$games games · $wins W · $losses L';
  }

  @override
  String get voiceJoin => 'Join the voice chat';

  @override
  String get voiceMute => 'Mute microphone';

  @override
  String get voiceUnmute => 'Unmute microphone';

  @override
  String get accountTitle => 'Create your account';

  @override
  String get accountSubtitle =>
      'You are playing with a temporary account. Create an account to unlock:';

  @override
  String get accountPerkMessages => 'Text and voice messages';

  @override
  String get accountPerkVoice => 'Voice chat during games';

  @override
  String get accountPerkFriends => 'Friends and player search';

  @override
  String get accountPerkPhoto => 'Your profile photo';

  @override
  String get accountPerkSave => 'Your progress on all your devices';

  @override
  String get signInGoogle => 'Continue with Google';

  @override
  String get signInFacebook => 'Continue with Facebook';

  @override
  String get signInApple => 'Continue with Apple';

  @override
  String get signInDiscord => 'Continue with Discord';

  @override
  String get signInEmail => 'Continue with email';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordHint => 'Password (8 characters minimum)';

  @override
  String get createAccountBtn => 'Create my account';

  @override
  String get signInBtn => 'Sign in';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get signInCancelled => 'Sign-in cancelled.';

  @override
  String get invalidCredentials => 'Wrong email or password.';

  @override
  String get tempAccountBanner => 'Temporary account';

  @override
  String get tempAccountHint =>
      'Create an account to unlock messages, calls and friends.';

  @override
  String get createAccountAction => 'Create an account';

  @override
  String get accountRequired => 'Account required';

  @override
  String get accountRequiredHint => 'Create an account to use this feature.';

  @override
  String get contestVoting => 'Vote in progress';

  @override
  String get contestAccepted => 'Word accepted by vote';

  @override
  String voteTally(int yes, int no) {
    return '$yes for · $no against';
  }

  @override
  String accountBonus(int xp) {
    return 'Account created! +$xp XP gift';
  }

  @override
  String get welcomeTitle2 => 'Welcome to Petit Bac';

  @override
  String get welcomeSub =>
      'Create an account to keep your progress and chat with friends, or just start playing.';

  @override
  String get playWithoutAccount => 'Play without an account';

  @override
  String get settingsAccount => 'Account';

  @override
  String get accountLinked => 'Linked';

  @override
  String get accountLink => 'Link';

  @override
  String get accountEmailNone => 'No email';

  @override
  String get accountEmailAdd => 'Add';

  @override
  String get accountManage => 'Manage my account';

  @override
  String get saveProgressTitle => 'Save your progress';

  @override
  String saveProgressHint(int xp) {
    return 'Create an account: keep your progress and chat with friends. +$xp XP gift!';
  }

  @override
  String get accountSubtitleNew => 'Create your account to unlock:';

  @override
  String get categoriesPickEach => 'Pick one by one';

  @override
  String get tabDuels => 'Duels';

  @override
  String get tabOnlineChallenges => 'Challenges';
}
