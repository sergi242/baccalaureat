// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Petit Bac';

  @override
  String get tagline => 'Le jeu du baccalauréat';

  @override
  String get welcomeTitle => 'Bienvenue !';

  @override
  String get choosePseudo => 'Choisis ton pseudo';

  @override
  String get pseudoHint => 'Pseudo';

  @override
  String get chooseAvatar => 'Choisis ton avatar';

  @override
  String get letsGo => 'C\'est parti !';

  @override
  String get navHome => 'Accueil';

  @override
  String get navRanking => 'Classement';

  @override
  String get navProfile => 'Profil';

  @override
  String get navSettings => 'Réglages';

  @override
  String hello(String name) {
    return 'Salut $name !';
  }

  @override
  String levelShort(int level) {
    return 'Niv. $level';
  }

  @override
  String xpProgress(int xp, int next) {
    return '$xp / $next XP';
  }

  @override
  String get quickPlay => 'Jouer';

  @override
  String get quickPlaySub => 'Partie rapide contre 3 joueurs IA';

  @override
  String get gameModes => 'Modes de jeu';

  @override
  String get onlineSection => 'En ligne';

  @override
  String get modeClassic => 'Classique';

  @override
  String get modeClassicDesc => 'Toi contre 1 à 5 joueurs IA';

  @override
  String get modeDuel => 'Duel';

  @override
  String get modeDuelDesc => '1 contre 1, que le meilleur gagne';

  @override
  String get modeRoyale => 'Battle Royale';

  @override
  String get modeRoyaleDesc => 'Le dernier de chaque manche est éliminé';

  @override
  String get modeSurvival => 'Survie';

  @override
  String get modeSurvivalDesc => 'Zéro erreur, le chrono raccourcit';

  @override
  String get modeDaily => 'Défi du jour';

  @override
  String get modeDailyDesc => 'Même lettre et mêmes catégories pour tous';

  @override
  String dailyDone(int score) {
    return 'Fait aujourd\'hui : $score pts';
  }

  @override
  String get createRoom => 'Créer une partie privée';

  @override
  String get joinRoom => 'Rejoindre avec un code';

  @override
  String get playStrangers => 'Jouer contre des inconnus';

  @override
  String get teamMode => 'Équipes';

  @override
  String get tournament => 'Tournoi';

  @override
  String get comingSoon => 'Bientôt';

  @override
  String get onlineSoonTitle => 'Multijoueur en ligne';

  @override
  String get onlineSoonBody =>
      'Les parties en ligne entre amis arrivent bientôt. En attendant, entraîne-toi contre l\'IA !';

  @override
  String get ok => 'OK';

  @override
  String get setupTitle => 'Préparer la partie';

  @override
  String get categories => 'Catégories';

  @override
  String categoriesCount(int count) {
    return '$count sélectionnées';
  }

  @override
  String get addCategory => 'Créer une catégorie';

  @override
  String get customCategoryHint => 'Ex : Instrument de musique';

  @override
  String get customCategoryNote =>
      'Les catégories perso ne sont pas dans le dictionnaire : conteste tes réponses pour les valider.';

  @override
  String get add => 'Ajouter';

  @override
  String get cancel => 'Annuler';

  @override
  String get timer => 'Chronomètre';

  @override
  String seconds(int count) {
    return '$count s';
  }

  @override
  String get roundsLabel => 'Manches';

  @override
  String get opponents => 'Adversaires IA';

  @override
  String get difficulty => 'Difficulté';

  @override
  String get diffEasy => 'Facile';

  @override
  String get diffMedium => 'Moyen';

  @override
  String get diffHard => 'Difficile';

  @override
  String get hardLetters => 'Exclure K, Q, W, X, Y, Z';

  @override
  String get startGame => 'Lancer la partie';

  @override
  String get minCategories => 'Choisis au moins 3 catégories';

  @override
  String roundOf(int current, int total) {
    return 'Manche $current/$total';
  }

  @override
  String roundN(int current) {
    return 'Manche $current';
  }

  @override
  String get drawingLetter => 'Tirage de la lettre…';

  @override
  String get theLetterIs => 'La lettre est';

  @override
  String get stop => 'STOP';

  @override
  String get fillAll => 'Remplis toutes les cases pour dire STOP';

  @override
  String saidStop(String name) {
    return '$name a dit STOP !';
  }

  @override
  String get youSaidStop => 'Tu as dit STOP !';

  @override
  String get timeUp => 'Temps écoulé !';

  @override
  String botFinished(String name) {
    return '$name a fini';
  }

  @override
  String get roundResults => 'Résultats de la manche';

  @override
  String get statusUnique => 'Unique';

  @override
  String get statusShared => 'Doublon';

  @override
  String get statusEmpty => 'Vide';

  @override
  String get statusWrongLetter => 'Mauvaise lettre';

  @override
  String get statusUnknown => 'Inconnu';

  @override
  String get contest => 'Contester';

  @override
  String get contested => 'Validé après contestation';

  @override
  String correctedTo(String word) {
    return 'Corrigé : $word';
  }

  @override
  String get roundRanking => 'Manche';

  @override
  String get overall => 'Total';

  @override
  String points(int count) {
    return '$count pts';
  }

  @override
  String get nextRound => 'Manche suivante';

  @override
  String get seeResults => 'Voir les résultats';

  @override
  String willBeEliminated(String name) {
    return '$name va être éliminé';
  }

  @override
  String get youWillBeEliminated => 'Tu es dernier : éliminé !';

  @override
  String get survivalFailed => 'Une erreur… la survie s\'arrête ici.';

  @override
  String get survivalOk => 'Sans faute ! Manche suivante, chrono réduit.';

  @override
  String get gameOver => 'Fin de partie';

  @override
  String get victory => 'Victoire !';

  @override
  String rankLabel(int rank, int total) {
    return 'Place $rank sur $total';
  }

  @override
  String survivedRounds(int count) {
    return '$count manches survécues';
  }

  @override
  String xpGained(int count) {
    return '+$count XP';
  }

  @override
  String get newTrophies => 'Nouveaux trophées';

  @override
  String get playAgain => 'Rejouer';

  @override
  String get backHome => 'Accueil';

  @override
  String get quitTitle => 'Quitter la partie ?';

  @override
  String get quitBody => 'Ta progression sera perdue.';

  @override
  String get quit => 'Quitter';

  @override
  String get othersAnswers => 'Réponses des autres';

  @override
  String get stats => 'Statistiques';

  @override
  String get statGames => 'Parties';

  @override
  String get statWins => 'Victoires';

  @override
  String get statWinRate => 'Victoires %';

  @override
  String get statPoints => 'Points totaux';

  @override
  String get statBest => 'Meilleur score';

  @override
  String get statWords => 'Mots valides';

  @override
  String get statUnique => 'Mots uniques';

  @override
  String get statSurvival => 'Record survie';

  @override
  String get history => 'Historique';

  @override
  String get noHistory => 'Aucune partie pour l\'instant. Lance-toi !';

  @override
  String get trophiesTitle => 'Trophées';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get save => 'Enregistrer';

  @override
  String get personalRecords => 'Records personnels';

  @override
  String get globalSoon =>
      'Classements mondial, par pays et saisons : bientôt en ligne';

  @override
  String get language => 'Langue';

  @override
  String get languageNote => 'La langue choisit aussi le dictionnaire du jeu.';

  @override
  String get systemLanguage => 'Langue du téléphone';

  @override
  String get sound => 'Sons';

  @override
  String get vibrations => 'Vibrations';

  @override
  String get scoringRules => 'Barème';

  @override
  String get ruleUnique => 'Réponse correcte et unique';

  @override
  String get ruleShared => 'Même réponse qu\'un autre joueur';

  @override
  String get ruleInvalid => 'Réponse fausse ou vide';

  @override
  String get ruleContest => 'Réponse contestée et validée';

  @override
  String get about => 'À propos';

  @override
  String get aboutBody =>
      'Dictionnaire intégré avec correction des fautes de frappe. Version 1.0';

  @override
  String get resetProgress => 'Réinitialiser';

  @override
  String get trophyFirstGame => 'Première partie';

  @override
  String get trophyFirstWin => 'Première victoire';

  @override
  String get trophyTenWins => '10 victoires';

  @override
  String get trophyHundredWords => '100 mots valides';

  @override
  String get trophyPerfectRound => 'Manche parfaite';

  @override
  String get trophySpeedy => 'Plus rapide que l\'éclair';

  @override
  String get trophySurvivor5 => 'Survivant : 5 manches';

  @override
  String get trophySurvivor10 => 'Survivant : 10 manches';

  @override
  String get trophyRoyaleWin => 'Roi du Battle Royale';

  @override
  String get trophyLevel5 => 'Niveau 5';

  @override
  String get trophyDailyPlayer => 'Défi du jour relevé';

  @override
  String get fullAlphabet => 'Partie complète (A → Z)';

  @override
  String get fullAlphabetDesc =>
      '26 manches, chaque lettre de l\'alphabet une fois';

  @override
  String get myCategories => 'Mes catégories';

  @override
  String get myCategoriesNote =>
      'Elles s\'ajoutent à la grille. Les réponses validées par contestation sont retenues, et les IA s\'en servent ensuite.';

  @override
  String get noCustomCategories => 'Aucune catégorie perso pour l\'instant.';

  @override
  String learnedCount(int count) {
    return '$count mots appris';
  }

  @override
  String get delete => 'Supprimer';

  @override
  String get onlineConnecting => 'Connexion au serveur…';

  @override
  String get onlineError =>
      'Serveur injoignable. Vérifie ta connexion ou l\'adresse du serveur dans les Réglages.';

  @override
  String get retry => 'Réessayer';

  @override
  String get chooseCountry => 'Ton pays (pour le classement par pays)';

  @override
  String get continueLabel => 'Continuer';

  @override
  String get roomCodeHint => 'Code à 6 caractères';

  @override
  String get join => 'Rejoindre';

  @override
  String get friends => 'Amis';

  @override
  String get leaderboards => 'Classements';

  @override
  String get teamsToggle => 'Équipes (2 contre 2 ou plus)';

  @override
  String get maxPlayers => 'Joueurs max';

  @override
  String get create => 'Créer';

  @override
  String get roomCode => 'Code de la partie';

  @override
  String get codeCopied => 'Code copié !';

  @override
  String playersCount(int count, int max) {
    return '$count/$max joueurs';
  }

  @override
  String get host => 'Hôte';

  @override
  String get needTwoPlayers => 'Il faut au moins 2 joueurs';

  @override
  String get waitingHost => 'En attente de l\'hôte…';

  @override
  String get publicAutostart =>
      'Recherche de joueurs… la partie démarre toute seule.';

  @override
  String get invite => 'Inviter';

  @override
  String inviteSent(String name) {
    return 'Invitation envoyée à $name';
  }

  @override
  String invitationFrom(String name) {
    return '$name t\'invite à jouer';
  }

  @override
  String get chat => 'Chat';

  @override
  String get chatHint => 'Écris un message…';

  @override
  String get noMessages => 'Pas encore de messages.';

  @override
  String teamN(int current) {
    return 'Équipe $current';
  }

  @override
  String get waitingAnswers => 'Récupération des réponses…';

  @override
  String get accept => 'Valider';

  @override
  String get reject => 'Refuser';

  @override
  String get contestOpen => 'Contestation : votez !';

  @override
  String get contestRejected => 'Mot refusé par vote';

  @override
  String votes(int yes, int no) {
    return 'Pour $yes · Contre $no';
  }

  @override
  String get lbGlobal => 'Monde';

  @override
  String get lbCountry => 'Mon pays';

  @override
  String get lbSeason => 'Saison';

  @override
  String get lbAllTime => 'Depuis toujours';

  @override
  String yourRank(int rank) {
    return 'Ta place : $rank';
  }

  @override
  String get noEntries =>
      'Personne pour l\'instant. Joue une partie en ligne !';

  @override
  String winsGames(int wins, int count) {
    return '$wins V · $count parties';
  }

  @override
  String get myFriendCode => 'Mon code ami';

  @override
  String get addFriend => 'Ajouter un ami';

  @override
  String get friendCodeHint => 'Code ami de ton pote';

  @override
  String get requests => 'Demandes reçues';

  @override
  String get pendingSent => 'En attente';

  @override
  String versus(int count, int wins, int losses) {
    return '$count parties ensemble · $wins V – $losses D';
  }

  @override
  String get noFriends => 'Ajoute tes amis avec leur code ami.';

  @override
  String get friendAdded => 'Demande envoyée !';

  @override
  String get serverUrl => 'Serveur en ligne';

  @override
  String get errGameStarted => 'La partie a déjà commencé.';

  @override
  String get errRoomFull => 'Ce salon est complet.';

  @override
  String get errNotFound => 'Code introuvable.';

  @override
  String get errGeneric => 'Oups, une erreur. Réessaie.';

  @override
  String playerJoined(String name) {
    return '$name a rejoint';
  }

  @override
  String playerLeft(String name) {
    return '$name est parti';
  }

  @override
  String get leaveRoom => 'Quitter le salon';

  @override
  String teamWins(int current) {
    return 'L\'équipe $current gagne !';
  }

  @override
  String get onlineGame => 'Partie en ligne';

  @override
  String get submittedWaiting => 'Réponses envoyées. En attente des autres…';

  @override
  String get modeOnline => 'En ligne';

  @override
  String get modeOnlineDesc => 'Partie contre de vrais joueurs';

  @override
  String get modeNearby => 'À proximité';

  @override
  String get modeNearbyDesc => 'Partie avec les gens autour de toi';

  @override
  String get duelRoom => 'Duel Room';

  @override
  String get duelRoomDesc => 'Joue avec les gens autour de toi, sans internet';

  @override
  String get nearbySearching => 'Recherche de joueurs autour de toi…';

  @override
  String get nearbyHint =>
      'Soyez sur le même Wi-Fi, ou connectez-vous au partage de connexion d\'un des téléphones. Pas besoin d\'internet.';

  @override
  String get hostRoom => 'Créer un salon ici';

  @override
  String get joinByIp => 'Rejoindre par adresse';

  @override
  String get ipHint => 'Adresse (ex : 192.168.1.20)';

  @override
  String yourAddress(String ip) {
    return 'Adresse de ce salon : $ip';
  }

  @override
  String get nearbyUnsupported =>
      'Le jeu à proximité n\'est pas disponible ici.';

  @override
  String get tapToJoin => 'Touche un salon pour le rejoindre';

  @override
  String get you => 'Toi';

  @override
  String get vs => 'Vs.';

  @override
  String get challenges => 'Défis';

  @override
  String get dailyMissions => 'Missions du jour';

  @override
  String missionPlay(int count) {
    return 'Joue $count parties';
  }

  @override
  String missionWin(int count) {
    return 'Remporte $count victoire';
  }

  @override
  String missionValid(int count) {
    return 'Trouve $count mots valides';
  }

  @override
  String missionUnique(int count) {
    return 'Trouve $count mots uniques';
  }

  @override
  String get missionPerfect => 'Fais une manche parfaite';

  @override
  String missionStop(int count) {
    return 'Dis STOP en premier $count fois';
  }

  @override
  String get missionMulti => 'Joue une partie en ligne ou à proximité';

  @override
  String missionSurvival(int count) {
    return 'Survis à $count manches en Survie';
  }

  @override
  String get missionFull => 'Termine une partie complète A → Z';

  @override
  String get claim => 'Récupérer';

  @override
  String get claimed => 'Récupéré';

  @override
  String get onlineDaily => 'Défi du jour classé';

  @override
  String get onlineDailyDesc =>
      'Même lettre pour tous les joueurs du monde. Un seul essai, classement par pays.';

  @override
  String dailyPlayers(int count) {
    return '$count joueurs aujourd\'hui';
  }

  @override
  String get playNow => 'Jouer maintenant';

  @override
  String yourScore(int score) {
    return 'Ton score : $score pts';
  }

  @override
  String get dailyRules =>
      '10 pts par bonne réponse + 1 pt par seconde restante';

  @override
  String get lbCountries => 'Pays';

  @override
  String get lbToday => 'Défi du jour';

  @override
  String playersN(int count) {
    return '$count joueurs';
  }

  @override
  String get seeRanking => 'Voir le classement';

  @override
  String get send => 'Envoyer';

  @override
  String get localGame => 'Partie locale';

  @override
  String get soloDaily => 'Défi du jour en solo';

  @override
  String get bracket => 'Tableau';

  @override
  String get tournaments => 'Tournois';

  @override
  String get createTournament => 'Créer un tournoi';

  @override
  String get joinTournament => 'Rejoindre avec un code';

  @override
  String get tournamentName => 'Nom du tournoi';

  @override
  String get tournamentRules =>
      'Élimination directe en 1 contre 1. Chaque match se joue en 3 manches. Égalité : manche décisive, puis meilleur classement.';

  @override
  String get tournamentCode => 'Code du tournoi';

  @override
  String get tournamentStart => 'Lancer le tournoi';

  @override
  String get needThreePlayers => 'Il faut au moins 3 joueurs';

  @override
  String get errTournamentStarted => 'Ce tournoi a déjà commencé.';

  @override
  String get errTournamentFull => 'Ce tournoi est complet.';

  @override
  String get tournamentRegistering => 'Inscriptions ouvertes';

  @override
  String get tournamentRunning => 'En cours';

  @override
  String get tournamentFinished => 'Terminé';

  @override
  String get noTournaments => 'Aucun tournoi pour l\'instant. Crées-en un !';

  @override
  String get roundFinal => 'Finale';

  @override
  String get roundSemi => 'Demi-finales';

  @override
  String get roundQuarter => 'Quarts de finale';

  @override
  String roundNumber(int current) {
    return 'Tour $current';
  }

  @override
  String get matchReady => 'Ton match est prêt !';

  @override
  String get playMatch => 'Jouer le match';

  @override
  String matchDeadline(int count) {
    return 'Rejoins dans $count s, sinon forfait';
  }

  @override
  String get matchWaiting => 'En attente de ton adversaire…';

  @override
  String get matchPending => 'À venir';

  @override
  String youAreEliminated(int current) {
    return 'Éliminé au tour $current';
  }

  @override
  String get youAreChampion => 'Tu es le champion !';

  @override
  String championName(String name) {
    return 'Champion : $name';
  }

  @override
  String get resultBye => 'Qualifié d\'office';

  @override
  String get resultForfeit => 'Forfait';

  @override
  String get resultWalkover => 'Absent';

  @override
  String get resultTiebreak => 'Départage';

  @override
  String seedN(int current) {
    return 'Tête de série $current';
  }

  @override
  String get backToBracket => 'Retour au tableau';

  @override
  String nextRoundAuto(int count) {
    return 'Manche suivante dans $count s';
  }

  @override
  String get suddenDeath => 'Manche décisive';

  @override
  String get tournamentMatch => 'Match de tournoi';

  @override
  String get leaveTournament => 'Quitter le tournoi';

  @override
  String get tournamentMatchLoser =>
      'Dommage ! Tu peux suivre la suite du tableau.';

  @override
  String pushInvite(String name) {
    return '$name t\'invite à jouer';
  }

  @override
  String get nearbyWifi => 'Wi-Fi';

  @override
  String get nearbyBluetooth => 'Bluetooth';

  @override
  String get nearbyTechHint =>
      'Wi-Fi : tous les téléphones sur le même réseau ou partage de connexion. Bluetooth : sans réseau, Android avec Android et iPhone avec iPhone.';

  @override
  String get bluetoothPermission =>
      'Autorise le Bluetooth et les appareils à proximité pour jouer sans réseau.';

  @override
  String get bluetoothFailed =>
      'Bluetooth indisponible (désactivé, autorisation refusée ou téléphone sans services Google). Le Wi-Fi reste actif.';

  @override
  String hostingOn(String tech) {
    return 'Salon visible en $tech';
  }

  @override
  String get navPlay => 'Jouer';

  @override
  String get navCommunity => 'Communauté';

  @override
  String get navTournaments => 'Tournois';

  @override
  String get navChallenges => 'Défis';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabTrophies => 'Trophées';

  @override
  String get tabHistory => 'Historique';

  @override
  String get tabMissions => 'Missions';

  @override
  String get tabDaily => 'Défi du jour';

  @override
  String get tabRankings => 'Classements';

  @override
  String get tabFriends => 'Amis';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsSound => 'Sons et vibrations';

  @override
  String get settingsServer => 'Serveur en ligne';

  @override
  String get settingsAbout => 'Barème et à propos';

  @override
  String get playModes => 'Modes de jeu';

  @override
  String get onlineHubTitle => 'Jouer en ligne';

  @override
  String get onlineHubStrangers => 'Contre des inconnus';

  @override
  String get onlineHubStrangersDesc => 'On te trouve une partie tout de suite';

  @override
  String get onlineHubPrivate => 'Salon privé';

  @override
  String get onlineHubPrivateDesc => 'Crée ta partie et invite tes amis';

  @override
  String get onlineHubJoin => 'Rejoindre avec un code';

  @override
  String get onlineHubJoinDesc => 'Tu as reçu un code de 6 caractères';

  @override
  String get onlineHubTeams => 'Par équipes';

  @override
  String get onlineHubTeamsDesc => '2 équipes, les points s\'additionnent';

  @override
  String get wizPrevious => 'Précédent';

  @override
  String get wizContinue => 'Continuer';

  @override
  String wizStepOf(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get wizRecap => 'Récapitulatif';

  @override
  String get wizRecapIntro => 'Vérifie avant de lancer.';

  @override
  String get wizCategoriesQ => 'Quelles catégories ?';

  @override
  String get wizCategoriesHint => 'Choisis un pack ou compose le tien.';

  @override
  String get wizRulesQ => 'Les règles du jeu';

  @override
  String get wizOpponentsQ => 'Contre qui ?';

  @override
  String get wizTypeQ => 'Quel type de partie ?';

  @override
  String get wizNameQ => 'Comment s\'appelle ton tournoi ?';

  @override
  String get wizSizeQ => 'Combien de joueurs ?';

  @override
  String get wizPseudoQ => 'Comment t\'appelles-tu ?';

  @override
  String get wizAvatarQ => 'Choisis ton avatar';

  @override
  String get wizReadyQ => 'Tout est prêt !';

  @override
  String get wizTimerQ => 'Combien de temps par manche ?';

  @override
  String get wizRoundsQ => 'Combien de manches ?';

  @override
  String get wizOpponentsHint => 'Les IA jouent à ton niveau.';

  @override
  String get presetClassic => 'Classique';

  @override
  String get presetTravel => 'Voyage';

  @override
  String get presetPop => 'Culture pop';

  @override
  String get presetSport => 'Sport';

  @override
  String get presetExpress => 'Express';

  @override
  String get presetCustom => 'Sur mesure';

  @override
  String get typeClassicDesc => 'Chacun pour soi';

  @override
  String get typeTeamsDesc => '2 équipes, les points s\'additionnent';

  @override
  String get continueSetup => 'Reprendre là où tu t\'étais arrêté ?';

  @override
  String get loading => 'Chargement…';

  @override
  String get needOnline =>
      'Connecte-toi au serveur pour accéder à cette section.';

  @override
  String get connect => 'Se connecter';

  @override
  String get noHistoryAction => 'Lancer une partie';

  @override
  String get noFriendsAction => 'Ajouter un ami';

  @override
  String get noTournamentsAction => 'Créer un tournoi';

  @override
  String get noEntriesAction => 'Jouer en ligne';

  @override
  String get tournamentLeaveConfirm => 'Quitter ce tournoi ?';

  @override
  String get profileSetup => 'Configurer mon profil';

  @override
  String get wizModeTeams => 'Équipes';

  @override
  String get wizModeSolo => 'Chacun pour soi';

  @override
  String get dailyAlreadyPlayed =>
      'Défi déjà joué aujourd\'hui. Tu peux rejouer pour améliorer ton score.';

  @override
  String get messages => 'Messages';

  @override
  String get friendsMenu => 'Amis';

  @override
  String get newMessage => 'Nouveau message';

  @override
  String get pickFriend => 'Choisis un ami';

  @override
  String get noConversations => 'Aucune conversation';

  @override
  String get noConversationsHint =>
      'Cherche un joueur par son pseudo pour discuter.';

  @override
  String get noMessagesYet => 'Dis bonjour !';

  @override
  String get typeMessage => 'Écris un message…';

  @override
  String get voiceMessage => 'Message vocal';

  @override
  String get recordingTitle => 'Enregistrement…';

  @override
  String get recordingHint =>
      'Touche le micro pour envoyer, la corbeille pour annuler.';

  @override
  String get micPermission =>
      'Autorise le micro pour envoyer des messages vocaux.';

  @override
  String get sendFailed => 'Message non envoyé. Réessaie.';

  @override
  String get voiceUnavailable =>
      'Les messages vocaux ne sont pas disponibles ici.';

  @override
  String get notFriendsChat => 'Seuls tes amis peuvent t\'écrire.';

  @override
  String get addFriendsFirst => 'Ajoute des amis pour discuter avec eux.';

  @override
  String get addFriendsAction => 'Ajouter des amis';

  @override
  String get wizCountryQ => 'De quel pays viens-tu ?';

  @override
  String get wizCountryHint =>
      'Ton drapeau s\'affiche dans les classements par pays.';

  @override
  String get searchCountry => 'Rechercher un pays';

  @override
  String get changeCountry => 'Changer de pays';

  @override
  String get noCountryFound => 'Aucun pays trouvé';

  @override
  String get yourCountry => 'Ton pays';

  @override
  String get searchPlayer => 'Chercher un joueur';

  @override
  String get searchPlayerHint => 'Pseudo du joueur (2 lettres minimum)';

  @override
  String get noPlayerFound => 'Aucun joueur trouvé';

  @override
  String get yourFriends => 'Tes amis';

  @override
  String get writeTo => 'Écrire';

  @override
  String get findByNickname => 'Chercher par pseudo';

  @override
  String get orFriendCode => 'Ou avec un code ami';

  @override
  String get sendRequest => 'Demander en ami';

  @override
  String get requestSent => 'Demande envoyée';

  @override
  String get noRequests => 'Aucune demande en attente.';

  @override
  String get tabRequests => 'Demandes';

  @override
  String get tabAdd => 'Ajouter';

  @override
  String get lbWeek => 'Semaine';

  @override
  String get lbMonth => 'Mois';

  @override
  String get lbYear => 'Année';

  @override
  String get photoTitle => 'Ma photo';

  @override
  String get photoGallery => 'Galerie';

  @override
  String get photoCamera => 'Appareil photo';

  @override
  String get photoFailed => 'Photo non envoyée. Réessaie.';

  @override
  String get faceToFace => 'Face à face';

  @override
  String get faceToFaceEmpty =>
      'Joue en ligne pour voir tes duels contre les autres joueurs.';

  @override
  String headToHeadLine(int games, int wins, int losses) {
    return '$games parties · $wins V · $losses D';
  }

  @override
  String get voiceJoin => 'Rejoindre le chat vocal';

  @override
  String get voiceMute => 'Couper le micro';

  @override
  String get voiceUnmute => 'Réactiver le micro';

  @override
  String get accountTitle => 'Crée ton compte';

  @override
  String get accountSubtitle =>
      'Tu joues avec un compte temporaire. Crée un compte pour débloquer :';

  @override
  String get accountPerkMessages => 'Messages écrits et vocaux';

  @override
  String get accountPerkVoice => 'Chat vocal pendant les parties';

  @override
  String get accountPerkFriends => 'Amis et recherche de joueurs';

  @override
  String get accountPerkPhoto => 'Ta photo de profil';

  @override
  String get accountPerkSave => 'Ta progression sur tous tes appareils';

  @override
  String get signInGoogle => 'Continuer avec Google';

  @override
  String get signInFacebook => 'Continuer avec Facebook';

  @override
  String get signInApple => 'Continuer avec Apple';

  @override
  String get signInDiscord => 'Continuer avec Discord';

  @override
  String get signInEmail => 'Continuer avec un e-mail';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordHint => 'Mot de passe (8 caractères minimum)';

  @override
  String get createAccountBtn => 'Créer mon compte';

  @override
  String get signInBtn => 'Me connecter';

  @override
  String get haveAccount => 'J\'ai déjà un compte';

  @override
  String get signInCancelled => 'Connexion annulée.';

  @override
  String get invalidCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get tempAccountBanner => 'Compte temporaire';

  @override
  String get tempAccountHint =>
      'Crée un compte pour débloquer messages, appels et amis.';

  @override
  String get createAccountAction => 'Créer un compte';

  @override
  String get accountRequired => 'Compte requis';

  @override
  String get accountRequiredHint =>
      'Crée un compte pour utiliser cette fonction.';

  @override
  String get contestVoting => 'Vote en cours';

  @override
  String get contestAccepted => 'Mot accepté par vote';

  @override
  String voteTally(int yes, int no) {
    return '$yes pour · $no contre';
  }

  @override
  String accountBonus(int xp) {
    return 'Compte créé ! +$xp XP offerts';
  }

  @override
  String get welcomeTitle2 => 'Bienvenue sur Petit Bac';

  @override
  String get welcomeSub =>
      'Crée un compte pour garder ta progression et parler avec tes amis, ou joue tout de suite.';

  @override
  String get playWithoutAccount => 'Jouer sans compte';

  @override
  String get settingsAccount => 'Compte';

  @override
  String get accountLinked => 'Lié';

  @override
  String get accountLink => 'Lier';

  @override
  String get accountEmailNone => 'Aucun e-mail';

  @override
  String get accountEmailAdd => 'Ajouter';

  @override
  String get accountManage => 'Gérer mon compte';

  @override
  String get saveProgressTitle => 'Sauvegarde ta progression';

  @override
  String saveProgressHint(int xp) {
    return 'Crée un compte : tes parties suivent ton compte, + de quoi écrire à tes amis. +$xp XP offerts !';
  }

  @override
  String get accountSubtitleNew => 'Crée ton compte pour débloquer :';

  @override
  String get categoriesPickEach => 'Choisir une par une';

  @override
  String get tabDuels => 'Duels';

  @override
  String get tabOnlineChallenges => 'Défis';
}
