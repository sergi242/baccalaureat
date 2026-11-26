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
    return 'Salut $name 👋';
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
  String get dailyAlreadyPlayed =>
      'Défi déjà joué aujourd\'hui. Tu peux rejouer pour améliorer ton score.';
}
