import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Petit Bac'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In fr, this message translates to:
  /// **'Le jeu du baccalauréat'**
  String get tagline;

  /// No description provided for @welcomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue !'**
  String get welcomeTitle;

  /// No description provided for @choosePseudo.
  ///
  /// In fr, this message translates to:
  /// **'Choisis ton pseudo'**
  String get choosePseudo;

  /// No description provided for @pseudoHint.
  ///
  /// In fr, this message translates to:
  /// **'Pseudo'**
  String get pseudoHint;

  /// No description provided for @chooseAvatar.
  ///
  /// In fr, this message translates to:
  /// **'Choisis ton avatar'**
  String get chooseAvatar;

  /// No description provided for @letsGo.
  ///
  /// In fr, this message translates to:
  /// **'C\'est parti !'**
  String get letsGo;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navRanking.
  ///
  /// In fr, this message translates to:
  /// **'Classement'**
  String get navRanking;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @navSettings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get navSettings;

  /// No description provided for @hello.
  ///
  /// In fr, this message translates to:
  /// **'Salut {name} !'**
  String hello(String name);

  /// No description provided for @levelShort.
  ///
  /// In fr, this message translates to:
  /// **'Niv. {level}'**
  String levelShort(int level);

  /// No description provided for @xpProgress.
  ///
  /// In fr, this message translates to:
  /// **'{xp} / {next} XP'**
  String xpProgress(int xp, int next);

  /// No description provided for @quickPlay.
  ///
  /// In fr, this message translates to:
  /// **'Jouer'**
  String get quickPlay;

  /// No description provided for @quickPlaySub.
  ///
  /// In fr, this message translates to:
  /// **'Partie rapide contre 3 joueurs IA'**
  String get quickPlaySub;

  /// No description provided for @gameModes.
  ///
  /// In fr, this message translates to:
  /// **'Modes de jeu'**
  String get gameModes;

  /// No description provided for @onlineSection.
  ///
  /// In fr, this message translates to:
  /// **'En ligne'**
  String get onlineSection;

  /// No description provided for @modeClassic.
  ///
  /// In fr, this message translates to:
  /// **'Classique'**
  String get modeClassic;

  /// No description provided for @modeClassicDesc.
  ///
  /// In fr, this message translates to:
  /// **'Toi contre 1 à 5 joueurs IA'**
  String get modeClassicDesc;

  /// No description provided for @modeDuel.
  ///
  /// In fr, this message translates to:
  /// **'Duel'**
  String get modeDuel;

  /// No description provided for @modeDuelDesc.
  ///
  /// In fr, this message translates to:
  /// **'1 contre 1, que le meilleur gagne'**
  String get modeDuelDesc;

  /// No description provided for @modeRoyale.
  ///
  /// In fr, this message translates to:
  /// **'Battle Royale'**
  String get modeRoyale;

  /// No description provided for @modeRoyaleDesc.
  ///
  /// In fr, this message translates to:
  /// **'Le dernier de chaque manche est éliminé'**
  String get modeRoyaleDesc;

  /// No description provided for @modeSurvival.
  ///
  /// In fr, this message translates to:
  /// **'Survie'**
  String get modeSurvival;

  /// No description provided for @modeSurvivalDesc.
  ///
  /// In fr, this message translates to:
  /// **'Zéro erreur, le chrono raccourcit'**
  String get modeSurvivalDesc;

  /// No description provided for @modeDaily.
  ///
  /// In fr, this message translates to:
  /// **'Défi du jour'**
  String get modeDaily;

  /// No description provided for @modeDailyDesc.
  ///
  /// In fr, this message translates to:
  /// **'Même lettre et mêmes catégories pour tous'**
  String get modeDailyDesc;

  /// No description provided for @dailyDone.
  ///
  /// In fr, this message translates to:
  /// **'Fait aujourd\'hui : {score} pts'**
  String dailyDone(int score);

  /// No description provided for @createRoom.
  ///
  /// In fr, this message translates to:
  /// **'Créer une partie privée'**
  String get createRoom;

  /// No description provided for @joinRoom.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre avec un code'**
  String get joinRoom;

  /// No description provided for @playStrangers.
  ///
  /// In fr, this message translates to:
  /// **'Jouer contre des inconnus'**
  String get playStrangers;

  /// No description provided for @teamMode.
  ///
  /// In fr, this message translates to:
  /// **'Équipes'**
  String get teamMode;

  /// No description provided for @tournament.
  ///
  /// In fr, this message translates to:
  /// **'Tournoi'**
  String get tournament;

  /// No description provided for @comingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt'**
  String get comingSoon;

  /// No description provided for @onlineSoonTitle.
  ///
  /// In fr, this message translates to:
  /// **'Multijoueur en ligne'**
  String get onlineSoonTitle;

  /// No description provided for @onlineSoonBody.
  ///
  /// In fr, this message translates to:
  /// **'Les parties en ligne entre amis arrivent bientôt. En attendant, entraîne-toi contre l\'IA !'**
  String get onlineSoonBody;

  /// No description provided for @ok.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @setupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Préparer la partie'**
  String get setupTitle;

  /// No description provided for @categories.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get categories;

  /// No description provided for @categoriesCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} sélectionnées'**
  String categoriesCount(int count);

  /// No description provided for @addCategory.
  ///
  /// In fr, this message translates to:
  /// **'Créer une catégorie'**
  String get addCategory;

  /// No description provided for @customCategoryHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex : Instrument de musique'**
  String get customCategoryHint;

  /// No description provided for @customCategoryNote.
  ///
  /// In fr, this message translates to:
  /// **'Les catégories perso ne sont pas dans le dictionnaire : conteste tes réponses pour les valider.'**
  String get customCategoryNote;

  /// No description provided for @add.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get add;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @timer.
  ///
  /// In fr, this message translates to:
  /// **'Chronomètre'**
  String get timer;

  /// No description provided for @seconds.
  ///
  /// In fr, this message translates to:
  /// **'{count} s'**
  String seconds(int count);

  /// No description provided for @roundsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Manches'**
  String get roundsLabel;

  /// No description provided for @opponents.
  ///
  /// In fr, this message translates to:
  /// **'Adversaires IA'**
  String get opponents;

  /// No description provided for @difficulty.
  ///
  /// In fr, this message translates to:
  /// **'Difficulté'**
  String get difficulty;

  /// No description provided for @diffEasy.
  ///
  /// In fr, this message translates to:
  /// **'Facile'**
  String get diffEasy;

  /// No description provided for @diffMedium.
  ///
  /// In fr, this message translates to:
  /// **'Moyen'**
  String get diffMedium;

  /// No description provided for @diffHard.
  ///
  /// In fr, this message translates to:
  /// **'Difficile'**
  String get diffHard;

  /// No description provided for @hardLetters.
  ///
  /// In fr, this message translates to:
  /// **'Exclure K, Q, W, X, Y, Z'**
  String get hardLetters;

  /// No description provided for @startGame.
  ///
  /// In fr, this message translates to:
  /// **'Lancer la partie'**
  String get startGame;

  /// No description provided for @minCategories.
  ///
  /// In fr, this message translates to:
  /// **'Choisis au moins 3 catégories'**
  String get minCategories;

  /// No description provided for @roundOf.
  ///
  /// In fr, this message translates to:
  /// **'Manche {current}/{total}'**
  String roundOf(int current, int total);

  /// No description provided for @roundN.
  ///
  /// In fr, this message translates to:
  /// **'Manche {current}'**
  String roundN(int current);

  /// No description provided for @drawingLetter.
  ///
  /// In fr, this message translates to:
  /// **'Tirage de la lettre…'**
  String get drawingLetter;

  /// No description provided for @theLetterIs.
  ///
  /// In fr, this message translates to:
  /// **'La lettre est'**
  String get theLetterIs;

  /// No description provided for @stop.
  ///
  /// In fr, this message translates to:
  /// **'STOP'**
  String get stop;

  /// No description provided for @fillAll.
  ///
  /// In fr, this message translates to:
  /// **'Remplis toutes les cases pour dire STOP'**
  String get fillAll;

  /// No description provided for @saidStop.
  ///
  /// In fr, this message translates to:
  /// **'{name} a dit STOP !'**
  String saidStop(String name);

  /// No description provided for @youSaidStop.
  ///
  /// In fr, this message translates to:
  /// **'Tu as dit STOP !'**
  String get youSaidStop;

  /// No description provided for @timeUp.
  ///
  /// In fr, this message translates to:
  /// **'Temps écoulé !'**
  String get timeUp;

  /// No description provided for @botFinished.
  ///
  /// In fr, this message translates to:
  /// **'{name} a fini'**
  String botFinished(String name);

  /// No description provided for @roundResults.
  ///
  /// In fr, this message translates to:
  /// **'Résultats de la manche'**
  String get roundResults;

  /// No description provided for @statusUnique.
  ///
  /// In fr, this message translates to:
  /// **'Unique'**
  String get statusUnique;

  /// No description provided for @statusShared.
  ///
  /// In fr, this message translates to:
  /// **'Doublon'**
  String get statusShared;

  /// No description provided for @statusEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Vide'**
  String get statusEmpty;

  /// No description provided for @statusWrongLetter.
  ///
  /// In fr, this message translates to:
  /// **'Mauvaise lettre'**
  String get statusWrongLetter;

  /// No description provided for @statusUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Inconnu'**
  String get statusUnknown;

  /// No description provided for @contest.
  ///
  /// In fr, this message translates to:
  /// **'Contester'**
  String get contest;

  /// No description provided for @contested.
  ///
  /// In fr, this message translates to:
  /// **'Validé après contestation'**
  String get contested;

  /// No description provided for @correctedTo.
  ///
  /// In fr, this message translates to:
  /// **'Corrigé : {word}'**
  String correctedTo(String word);

  /// No description provided for @roundRanking.
  ///
  /// In fr, this message translates to:
  /// **'Manche'**
  String get roundRanking;

  /// No description provided for @overall.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get overall;

  /// No description provided for @points.
  ///
  /// In fr, this message translates to:
  /// **'{count} pts'**
  String points(int count);

  /// No description provided for @nextRound.
  ///
  /// In fr, this message translates to:
  /// **'Manche suivante'**
  String get nextRound;

  /// No description provided for @seeResults.
  ///
  /// In fr, this message translates to:
  /// **'Voir les résultats'**
  String get seeResults;

  /// No description provided for @willBeEliminated.
  ///
  /// In fr, this message translates to:
  /// **'{name} va être éliminé'**
  String willBeEliminated(String name);

  /// No description provided for @youWillBeEliminated.
  ///
  /// In fr, this message translates to:
  /// **'Tu es dernier : éliminé !'**
  String get youWillBeEliminated;

  /// No description provided for @survivalFailed.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur… la survie s\'arrête ici.'**
  String get survivalFailed;

  /// No description provided for @survivalOk.
  ///
  /// In fr, this message translates to:
  /// **'Sans faute ! Manche suivante, chrono réduit.'**
  String get survivalOk;

  /// No description provided for @gameOver.
  ///
  /// In fr, this message translates to:
  /// **'Fin de partie'**
  String get gameOver;

  /// No description provided for @victory.
  ///
  /// In fr, this message translates to:
  /// **'Victoire !'**
  String get victory;

  /// No description provided for @rankLabel.
  ///
  /// In fr, this message translates to:
  /// **'Place {rank} sur {total}'**
  String rankLabel(int rank, int total);

  /// No description provided for @survivedRounds.
  ///
  /// In fr, this message translates to:
  /// **'{count} manches survécues'**
  String survivedRounds(int count);

  /// No description provided for @xpGained.
  ///
  /// In fr, this message translates to:
  /// **'+{count} XP'**
  String xpGained(int count);

  /// No description provided for @newTrophies.
  ///
  /// In fr, this message translates to:
  /// **'Nouveaux trophées'**
  String get newTrophies;

  /// No description provided for @playAgain.
  ///
  /// In fr, this message translates to:
  /// **'Rejouer'**
  String get playAgain;

  /// No description provided for @backHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get backHome;

  /// No description provided for @quitTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quitter la partie ?'**
  String get quitTitle;

  /// No description provided for @quitBody.
  ///
  /// In fr, this message translates to:
  /// **'Ta progression sera perdue.'**
  String get quitBody;

  /// No description provided for @quit.
  ///
  /// In fr, this message translates to:
  /// **'Quitter'**
  String get quit;

  /// No description provided for @othersAnswers.
  ///
  /// In fr, this message translates to:
  /// **'Réponses des autres'**
  String get othersAnswers;

  /// No description provided for @stats.
  ///
  /// In fr, this message translates to:
  /// **'Statistiques'**
  String get stats;

  /// No description provided for @statGames.
  ///
  /// In fr, this message translates to:
  /// **'Parties'**
  String get statGames;

  /// No description provided for @statWins.
  ///
  /// In fr, this message translates to:
  /// **'Victoires'**
  String get statWins;

  /// No description provided for @statWinRate.
  ///
  /// In fr, this message translates to:
  /// **'Victoires %'**
  String get statWinRate;

  /// No description provided for @statPoints.
  ///
  /// In fr, this message translates to:
  /// **'Points totaux'**
  String get statPoints;

  /// No description provided for @statBest.
  ///
  /// In fr, this message translates to:
  /// **'Meilleur score'**
  String get statBest;

  /// No description provided for @statWords.
  ///
  /// In fr, this message translates to:
  /// **'Mots valides'**
  String get statWords;

  /// No description provided for @statUnique.
  ///
  /// In fr, this message translates to:
  /// **'Mots uniques'**
  String get statUnique;

  /// No description provided for @statSurvival.
  ///
  /// In fr, this message translates to:
  /// **'Record survie'**
  String get statSurvival;

  /// No description provided for @history.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get history;

  /// No description provided for @noHistory.
  ///
  /// In fr, this message translates to:
  /// **'Aucune partie pour l\'instant. Lance-toi !'**
  String get noHistory;

  /// No description provided for @trophiesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Trophées'**
  String get trophiesTitle;

  /// No description provided for @editProfile.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get editProfile;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @personalRecords.
  ///
  /// In fr, this message translates to:
  /// **'Records personnels'**
  String get personalRecords;

  /// No description provided for @globalSoon.
  ///
  /// In fr, this message translates to:
  /// **'Classements mondial, par pays et saisons : bientôt en ligne'**
  String get globalSoon;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @languageNote.
  ///
  /// In fr, this message translates to:
  /// **'La langue choisit aussi le dictionnaire du jeu.'**
  String get languageNote;

  /// No description provided for @systemLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue du téléphone'**
  String get systemLanguage;

  /// No description provided for @sound.
  ///
  /// In fr, this message translates to:
  /// **'Sons'**
  String get sound;

  /// No description provided for @vibrations.
  ///
  /// In fr, this message translates to:
  /// **'Vibrations'**
  String get vibrations;

  /// No description provided for @scoringRules.
  ///
  /// In fr, this message translates to:
  /// **'Barème'**
  String get scoringRules;

  /// No description provided for @ruleUnique.
  ///
  /// In fr, this message translates to:
  /// **'Réponse correcte et unique'**
  String get ruleUnique;

  /// No description provided for @ruleShared.
  ///
  /// In fr, this message translates to:
  /// **'Même réponse qu\'un autre joueur'**
  String get ruleShared;

  /// No description provided for @ruleInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Réponse fausse ou vide'**
  String get ruleInvalid;

  /// No description provided for @ruleContest.
  ///
  /// In fr, this message translates to:
  /// **'Réponse contestée et validée'**
  String get ruleContest;

  /// No description provided for @about.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get about;

  /// No description provided for @aboutBody.
  ///
  /// In fr, this message translates to:
  /// **'Dictionnaire intégré avec correction des fautes de frappe. Version 1.0'**
  String get aboutBody;

  /// No description provided for @resetProgress.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get resetProgress;

  /// No description provided for @trophyFirstGame.
  ///
  /// In fr, this message translates to:
  /// **'Première partie'**
  String get trophyFirstGame;

  /// No description provided for @trophyFirstWin.
  ///
  /// In fr, this message translates to:
  /// **'Première victoire'**
  String get trophyFirstWin;

  /// No description provided for @trophyTenWins.
  ///
  /// In fr, this message translates to:
  /// **'10 victoires'**
  String get trophyTenWins;

  /// No description provided for @trophyHundredWords.
  ///
  /// In fr, this message translates to:
  /// **'100 mots valides'**
  String get trophyHundredWords;

  /// No description provided for @trophyPerfectRound.
  ///
  /// In fr, this message translates to:
  /// **'Manche parfaite'**
  String get trophyPerfectRound;

  /// No description provided for @trophySpeedy.
  ///
  /// In fr, this message translates to:
  /// **'Plus rapide que l\'éclair'**
  String get trophySpeedy;

  /// No description provided for @trophySurvivor5.
  ///
  /// In fr, this message translates to:
  /// **'Survivant : 5 manches'**
  String get trophySurvivor5;

  /// No description provided for @trophySurvivor10.
  ///
  /// In fr, this message translates to:
  /// **'Survivant : 10 manches'**
  String get trophySurvivor10;

  /// No description provided for @trophyRoyaleWin.
  ///
  /// In fr, this message translates to:
  /// **'Roi du Battle Royale'**
  String get trophyRoyaleWin;

  /// No description provided for @trophyLevel5.
  ///
  /// In fr, this message translates to:
  /// **'Niveau 5'**
  String get trophyLevel5;

  /// No description provided for @trophyDailyPlayer.
  ///
  /// In fr, this message translates to:
  /// **'Défi du jour relevé'**
  String get trophyDailyPlayer;

  /// No description provided for @fullAlphabet.
  ///
  /// In fr, this message translates to:
  /// **'Partie complète (A → Z)'**
  String get fullAlphabet;

  /// No description provided for @fullAlphabetDesc.
  ///
  /// In fr, this message translates to:
  /// **'26 manches, chaque lettre de l\'alphabet une fois'**
  String get fullAlphabetDesc;

  /// No description provided for @myCategories.
  ///
  /// In fr, this message translates to:
  /// **'Mes catégories'**
  String get myCategories;

  /// No description provided for @myCategoriesNote.
  ///
  /// In fr, this message translates to:
  /// **'Elles s\'ajoutent à la grille. Les réponses validées par contestation sont retenues, et les IA s\'en servent ensuite.'**
  String get myCategoriesNote;

  /// No description provided for @noCustomCategories.
  ///
  /// In fr, this message translates to:
  /// **'Aucune catégorie perso pour l\'instant.'**
  String get noCustomCategories;

  /// No description provided for @learnedCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} mots appris'**
  String learnedCount(int count);

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @onlineConnecting.
  ///
  /// In fr, this message translates to:
  /// **'Connexion au serveur…'**
  String get onlineConnecting;

  /// No description provided for @onlineError.
  ///
  /// In fr, this message translates to:
  /// **'Serveur injoignable. Vérifie ta connexion ou l\'adresse du serveur dans les Réglages.'**
  String get onlineError;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @chooseCountry.
  ///
  /// In fr, this message translates to:
  /// **'Ton pays (pour le classement par pays)'**
  String get chooseCountry;

  /// No description provided for @continueLabel.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get continueLabel;

  /// No description provided for @roomCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'Code à 6 caractères'**
  String get roomCodeHint;

  /// No description provided for @join.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre'**
  String get join;

  /// No description provided for @friends.
  ///
  /// In fr, this message translates to:
  /// **'Amis'**
  String get friends;

  /// No description provided for @leaderboards.
  ///
  /// In fr, this message translates to:
  /// **'Classements'**
  String get leaderboards;

  /// No description provided for @teamsToggle.
  ///
  /// In fr, this message translates to:
  /// **'Équipes (2 contre 2 ou plus)'**
  String get teamsToggle;

  /// No description provided for @maxPlayers.
  ///
  /// In fr, this message translates to:
  /// **'Joueurs max'**
  String get maxPlayers;

  /// No description provided for @create.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get create;

  /// No description provided for @roomCode.
  ///
  /// In fr, this message translates to:
  /// **'Code de la partie'**
  String get roomCode;

  /// No description provided for @codeCopied.
  ///
  /// In fr, this message translates to:
  /// **'Code copié !'**
  String get codeCopied;

  /// No description provided for @playersCount.
  ///
  /// In fr, this message translates to:
  /// **'{count}/{max} joueurs'**
  String playersCount(int count, int max);

  /// No description provided for @host.
  ///
  /// In fr, this message translates to:
  /// **'Hôte'**
  String get host;

  /// No description provided for @needTwoPlayers.
  ///
  /// In fr, this message translates to:
  /// **'Il faut au moins 2 joueurs'**
  String get needTwoPlayers;

  /// No description provided for @waitingHost.
  ///
  /// In fr, this message translates to:
  /// **'En attente de l\'hôte…'**
  String get waitingHost;

  /// No description provided for @publicAutostart.
  ///
  /// In fr, this message translates to:
  /// **'Recherche de joueurs… la partie démarre toute seule.'**
  String get publicAutostart;

  /// No description provided for @invite.
  ///
  /// In fr, this message translates to:
  /// **'Inviter'**
  String get invite;

  /// No description provided for @inviteSent.
  ///
  /// In fr, this message translates to:
  /// **'Invitation envoyée à {name}'**
  String inviteSent(String name);

  /// No description provided for @invitationFrom.
  ///
  /// In fr, this message translates to:
  /// **'{name} t\'invite à jouer'**
  String invitationFrom(String name);

  /// No description provided for @chat.
  ///
  /// In fr, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @chatHint.
  ///
  /// In fr, this message translates to:
  /// **'Écris un message…'**
  String get chatHint;

  /// No description provided for @noMessages.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de messages.'**
  String get noMessages;

  /// No description provided for @teamN.
  ///
  /// In fr, this message translates to:
  /// **'Équipe {current}'**
  String teamN(int current);

  /// No description provided for @waitingAnswers.
  ///
  /// In fr, this message translates to:
  /// **'Récupération des réponses…'**
  String get waitingAnswers;

  /// No description provided for @accept.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get reject;

  /// No description provided for @contestOpen.
  ///
  /// In fr, this message translates to:
  /// **'Contestation : votez !'**
  String get contestOpen;

  /// No description provided for @contestRejected.
  ///
  /// In fr, this message translates to:
  /// **'Mot refusé par vote'**
  String get contestRejected;

  /// No description provided for @votes.
  ///
  /// In fr, this message translates to:
  /// **'Pour {yes} · Contre {no}'**
  String votes(int yes, int no);

  /// No description provided for @lbGlobal.
  ///
  /// In fr, this message translates to:
  /// **'Monde'**
  String get lbGlobal;

  /// No description provided for @lbCountry.
  ///
  /// In fr, this message translates to:
  /// **'Mon pays'**
  String get lbCountry;

  /// No description provided for @lbSeason.
  ///
  /// In fr, this message translates to:
  /// **'Saison'**
  String get lbSeason;

  /// No description provided for @lbAllTime.
  ///
  /// In fr, this message translates to:
  /// **'Depuis toujours'**
  String get lbAllTime;

  /// No description provided for @yourRank.
  ///
  /// In fr, this message translates to:
  /// **'Ta place : {rank}'**
  String yourRank(int rank);

  /// No description provided for @noEntries.
  ///
  /// In fr, this message translates to:
  /// **'Personne pour l\'instant. Joue une partie en ligne !'**
  String get noEntries;

  /// No description provided for @winsGames.
  ///
  /// In fr, this message translates to:
  /// **'{wins} V · {count} parties'**
  String winsGames(int wins, int count);

  /// No description provided for @myFriendCode.
  ///
  /// In fr, this message translates to:
  /// **'Mon code ami'**
  String get myFriendCode;

  /// No description provided for @addFriend.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un ami'**
  String get addFriend;

  /// No description provided for @friendCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'Code ami de ton pote'**
  String get friendCodeHint;

  /// No description provided for @requests.
  ///
  /// In fr, this message translates to:
  /// **'Demandes reçues'**
  String get requests;

  /// No description provided for @pendingSent.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get pendingSent;

  /// No description provided for @versus.
  ///
  /// In fr, this message translates to:
  /// **'{count} parties ensemble · {wins} V – {losses} D'**
  String versus(int count, int wins, int losses);

  /// No description provided for @noFriends.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute tes amis avec leur code ami.'**
  String get noFriends;

  /// No description provided for @friendAdded.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée !'**
  String get friendAdded;

  /// No description provided for @serverUrl.
  ///
  /// In fr, this message translates to:
  /// **'Serveur en ligne'**
  String get serverUrl;

  /// No description provided for @errGameStarted.
  ///
  /// In fr, this message translates to:
  /// **'La partie a déjà commencé.'**
  String get errGameStarted;

  /// No description provided for @errRoomFull.
  ///
  /// In fr, this message translates to:
  /// **'Ce salon est complet.'**
  String get errRoomFull;

  /// No description provided for @errNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Code introuvable.'**
  String get errNotFound;

  /// No description provided for @errGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Oups, une erreur. Réessaie.'**
  String get errGeneric;

  /// No description provided for @playerJoined.
  ///
  /// In fr, this message translates to:
  /// **'{name} a rejoint'**
  String playerJoined(String name);

  /// No description provided for @playerLeft.
  ///
  /// In fr, this message translates to:
  /// **'{name} est parti'**
  String playerLeft(String name);

  /// No description provided for @leaveRoom.
  ///
  /// In fr, this message translates to:
  /// **'Quitter le salon'**
  String get leaveRoom;

  /// No description provided for @teamWins.
  ///
  /// In fr, this message translates to:
  /// **'L\'équipe {current} gagne !'**
  String teamWins(int current);

  /// No description provided for @onlineGame.
  ///
  /// In fr, this message translates to:
  /// **'Partie en ligne'**
  String get onlineGame;

  /// No description provided for @submittedWaiting.
  ///
  /// In fr, this message translates to:
  /// **'Réponses envoyées. En attente des autres…'**
  String get submittedWaiting;

  /// No description provided for @modeOnline.
  ///
  /// In fr, this message translates to:
  /// **'En ligne'**
  String get modeOnline;

  /// No description provided for @modeOnlineDesc.
  ///
  /// In fr, this message translates to:
  /// **'Partie contre de vrais joueurs'**
  String get modeOnlineDesc;

  /// No description provided for @modeNearby.
  ///
  /// In fr, this message translates to:
  /// **'À proximité'**
  String get modeNearby;

  /// No description provided for @modeNearbyDesc.
  ///
  /// In fr, this message translates to:
  /// **'Partie avec les gens autour de toi'**
  String get modeNearbyDesc;

  /// No description provided for @duelRoom.
  ///
  /// In fr, this message translates to:
  /// **'Duel Room'**
  String get duelRoom;

  /// No description provided for @duelRoomDesc.
  ///
  /// In fr, this message translates to:
  /// **'Joue avec les gens autour de toi, sans internet'**
  String get duelRoomDesc;

  /// No description provided for @nearbySearching.
  ///
  /// In fr, this message translates to:
  /// **'Recherche de joueurs autour de toi…'**
  String get nearbySearching;

  /// No description provided for @nearbyHint.
  ///
  /// In fr, this message translates to:
  /// **'Soyez sur le même Wi-Fi, ou connectez-vous au partage de connexion d\'un des téléphones. Pas besoin d\'internet.'**
  String get nearbyHint;

  /// No description provided for @hostRoom.
  ///
  /// In fr, this message translates to:
  /// **'Créer un salon ici'**
  String get hostRoom;

  /// No description provided for @joinByIp.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre par adresse'**
  String get joinByIp;

  /// No description provided for @ipHint.
  ///
  /// In fr, this message translates to:
  /// **'Adresse (ex : 192.168.1.20)'**
  String get ipHint;

  /// No description provided for @yourAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse de ce salon : {ip}'**
  String yourAddress(String ip);

  /// No description provided for @nearbyUnsupported.
  ///
  /// In fr, this message translates to:
  /// **'Le jeu à proximité n\'est pas disponible ici.'**
  String get nearbyUnsupported;

  /// No description provided for @tapToJoin.
  ///
  /// In fr, this message translates to:
  /// **'Touche un salon pour le rejoindre'**
  String get tapToJoin;

  /// No description provided for @you.
  ///
  /// In fr, this message translates to:
  /// **'Toi'**
  String get you;

  /// No description provided for @vs.
  ///
  /// In fr, this message translates to:
  /// **'Vs.'**
  String get vs;

  /// No description provided for @challenges.
  ///
  /// In fr, this message translates to:
  /// **'Défis'**
  String get challenges;

  /// No description provided for @dailyMissions.
  ///
  /// In fr, this message translates to:
  /// **'Missions du jour'**
  String get dailyMissions;

  /// No description provided for @missionPlay.
  ///
  /// In fr, this message translates to:
  /// **'Joue {count} parties'**
  String missionPlay(int count);

  /// No description provided for @missionWin.
  ///
  /// In fr, this message translates to:
  /// **'Remporte {count} victoire'**
  String missionWin(int count);

  /// No description provided for @missionValid.
  ///
  /// In fr, this message translates to:
  /// **'Trouve {count} mots valides'**
  String missionValid(int count);

  /// No description provided for @missionUnique.
  ///
  /// In fr, this message translates to:
  /// **'Trouve {count} mots uniques'**
  String missionUnique(int count);

  /// No description provided for @missionPerfect.
  ///
  /// In fr, this message translates to:
  /// **'Fais une manche parfaite'**
  String get missionPerfect;

  /// No description provided for @missionStop.
  ///
  /// In fr, this message translates to:
  /// **'Dis STOP en premier {count} fois'**
  String missionStop(int count);

  /// No description provided for @missionMulti.
  ///
  /// In fr, this message translates to:
  /// **'Joue une partie en ligne ou à proximité'**
  String get missionMulti;

  /// No description provided for @missionSurvival.
  ///
  /// In fr, this message translates to:
  /// **'Survis à {count} manches en Survie'**
  String missionSurvival(int count);

  /// No description provided for @missionFull.
  ///
  /// In fr, this message translates to:
  /// **'Termine une partie complète A → Z'**
  String get missionFull;

  /// No description provided for @claim.
  ///
  /// In fr, this message translates to:
  /// **'Récupérer'**
  String get claim;

  /// No description provided for @claimed.
  ///
  /// In fr, this message translates to:
  /// **'Récupéré'**
  String get claimed;

  /// No description provided for @onlineDaily.
  ///
  /// In fr, this message translates to:
  /// **'Défi du jour classé'**
  String get onlineDaily;

  /// No description provided for @onlineDailyDesc.
  ///
  /// In fr, this message translates to:
  /// **'Même lettre pour tous les joueurs du monde. Un seul essai, classement par pays.'**
  String get onlineDailyDesc;

  /// No description provided for @dailyPlayers.
  ///
  /// In fr, this message translates to:
  /// **'{count} joueurs aujourd\'hui'**
  String dailyPlayers(int count);

  /// No description provided for @playNow.
  ///
  /// In fr, this message translates to:
  /// **'Jouer maintenant'**
  String get playNow;

  /// No description provided for @yourScore.
  ///
  /// In fr, this message translates to:
  /// **'Ton score : {score} pts'**
  String yourScore(int score);

  /// No description provided for @dailyRules.
  ///
  /// In fr, this message translates to:
  /// **'10 pts par bonne réponse + 1 pt par seconde restante'**
  String get dailyRules;

  /// No description provided for @lbCountries.
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get lbCountries;

  /// No description provided for @lbToday.
  ///
  /// In fr, this message translates to:
  /// **'Défi du jour'**
  String get lbToday;

  /// No description provided for @playersN.
  ///
  /// In fr, this message translates to:
  /// **'{count} joueurs'**
  String playersN(int count);

  /// No description provided for @seeRanking.
  ///
  /// In fr, this message translates to:
  /// **'Voir le classement'**
  String get seeRanking;

  /// No description provided for @send.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get send;

  /// No description provided for @localGame.
  ///
  /// In fr, this message translates to:
  /// **'Partie locale'**
  String get localGame;

  /// No description provided for @soloDaily.
  ///
  /// In fr, this message translates to:
  /// **'Défi du jour en solo'**
  String get soloDaily;

  /// No description provided for @bracket.
  ///
  /// In fr, this message translates to:
  /// **'Tableau'**
  String get bracket;

  /// No description provided for @tournaments.
  ///
  /// In fr, this message translates to:
  /// **'Tournois'**
  String get tournaments;

  /// No description provided for @createTournament.
  ///
  /// In fr, this message translates to:
  /// **'Créer un tournoi'**
  String get createTournament;

  /// No description provided for @joinTournament.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre avec un code'**
  String get joinTournament;

  /// No description provided for @tournamentName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du tournoi'**
  String get tournamentName;

  /// No description provided for @tournamentRules.
  ///
  /// In fr, this message translates to:
  /// **'Élimination directe en 1 contre 1. Chaque match se joue en 3 manches. Égalité : manche décisive, puis meilleur classement.'**
  String get tournamentRules;

  /// No description provided for @tournamentCode.
  ///
  /// In fr, this message translates to:
  /// **'Code du tournoi'**
  String get tournamentCode;

  /// No description provided for @tournamentStart.
  ///
  /// In fr, this message translates to:
  /// **'Lancer le tournoi'**
  String get tournamentStart;

  /// No description provided for @needThreePlayers.
  ///
  /// In fr, this message translates to:
  /// **'Il faut au moins 3 joueurs'**
  String get needThreePlayers;

  /// No description provided for @errTournamentStarted.
  ///
  /// In fr, this message translates to:
  /// **'Ce tournoi a déjà commencé.'**
  String get errTournamentStarted;

  /// No description provided for @errTournamentFull.
  ///
  /// In fr, this message translates to:
  /// **'Ce tournoi est complet.'**
  String get errTournamentFull;

  /// No description provided for @tournamentRegistering.
  ///
  /// In fr, this message translates to:
  /// **'Inscriptions ouvertes'**
  String get tournamentRegistering;

  /// No description provided for @tournamentRunning.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get tournamentRunning;

  /// No description provided for @tournamentFinished.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get tournamentFinished;

  /// No description provided for @noTournaments.
  ///
  /// In fr, this message translates to:
  /// **'Aucun tournoi pour l\'instant. Crées-en un !'**
  String get noTournaments;

  /// No description provided for @roundFinal.
  ///
  /// In fr, this message translates to:
  /// **'Finale'**
  String get roundFinal;

  /// No description provided for @roundSemi.
  ///
  /// In fr, this message translates to:
  /// **'Demi-finales'**
  String get roundSemi;

  /// No description provided for @roundQuarter.
  ///
  /// In fr, this message translates to:
  /// **'Quarts de finale'**
  String get roundQuarter;

  /// No description provided for @roundNumber.
  ///
  /// In fr, this message translates to:
  /// **'Tour {current}'**
  String roundNumber(int current);

  /// No description provided for @matchReady.
  ///
  /// In fr, this message translates to:
  /// **'Ton match est prêt !'**
  String get matchReady;

  /// No description provided for @playMatch.
  ///
  /// In fr, this message translates to:
  /// **'Jouer le match'**
  String get playMatch;

  /// No description provided for @matchDeadline.
  ///
  /// In fr, this message translates to:
  /// **'Rejoins dans {count} s, sinon forfait'**
  String matchDeadline(int count);

  /// No description provided for @matchWaiting.
  ///
  /// In fr, this message translates to:
  /// **'En attente de ton adversaire…'**
  String get matchWaiting;

  /// No description provided for @matchPending.
  ///
  /// In fr, this message translates to:
  /// **'À venir'**
  String get matchPending;

  /// No description provided for @youAreEliminated.
  ///
  /// In fr, this message translates to:
  /// **'Éliminé au tour {current}'**
  String youAreEliminated(int current);

  /// No description provided for @youAreChampion.
  ///
  /// In fr, this message translates to:
  /// **'Tu es le champion !'**
  String get youAreChampion;

  /// No description provided for @championName.
  ///
  /// In fr, this message translates to:
  /// **'Champion : {name}'**
  String championName(String name);

  /// No description provided for @resultBye.
  ///
  /// In fr, this message translates to:
  /// **'Qualifié d\'office'**
  String get resultBye;

  /// No description provided for @resultForfeit.
  ///
  /// In fr, this message translates to:
  /// **'Forfait'**
  String get resultForfeit;

  /// No description provided for @resultWalkover.
  ///
  /// In fr, this message translates to:
  /// **'Absent'**
  String get resultWalkover;

  /// No description provided for @resultTiebreak.
  ///
  /// In fr, this message translates to:
  /// **'Départage'**
  String get resultTiebreak;

  /// No description provided for @seedN.
  ///
  /// In fr, this message translates to:
  /// **'Tête de série {current}'**
  String seedN(int current);

  /// No description provided for @backToBracket.
  ///
  /// In fr, this message translates to:
  /// **'Retour au tableau'**
  String get backToBracket;

  /// No description provided for @nextRoundAuto.
  ///
  /// In fr, this message translates to:
  /// **'Manche suivante dans {count} s'**
  String nextRoundAuto(int count);

  /// No description provided for @suddenDeath.
  ///
  /// In fr, this message translates to:
  /// **'Manche décisive'**
  String get suddenDeath;

  /// No description provided for @tournamentMatch.
  ///
  /// In fr, this message translates to:
  /// **'Match de tournoi'**
  String get tournamentMatch;

  /// No description provided for @leaveTournament.
  ///
  /// In fr, this message translates to:
  /// **'Quitter le tournoi'**
  String get leaveTournament;

  /// No description provided for @tournamentMatchLoser.
  ///
  /// In fr, this message translates to:
  /// **'Dommage ! Tu peux suivre la suite du tableau.'**
  String get tournamentMatchLoser;

  /// No description provided for @pushInvite.
  ///
  /// In fr, this message translates to:
  /// **'{name} t\'invite à jouer'**
  String pushInvite(String name);

  /// No description provided for @nearbyWifi.
  ///
  /// In fr, this message translates to:
  /// **'Wi-Fi'**
  String get nearbyWifi;

  /// No description provided for @nearbyBluetooth.
  ///
  /// In fr, this message translates to:
  /// **'Bluetooth'**
  String get nearbyBluetooth;

  /// No description provided for @nearbyTechHint.
  ///
  /// In fr, this message translates to:
  /// **'Wi-Fi : tous les téléphones sur le même réseau ou partage de connexion. Bluetooth : sans réseau, Android avec Android et iPhone avec iPhone.'**
  String get nearbyTechHint;

  /// No description provided for @bluetoothPermission.
  ///
  /// In fr, this message translates to:
  /// **'Autorise le Bluetooth et les appareils à proximité pour jouer sans réseau.'**
  String get bluetoothPermission;

  /// No description provided for @bluetoothFailed.
  ///
  /// In fr, this message translates to:
  /// **'Bluetooth indisponible (désactivé, autorisation refusée ou téléphone sans services Google). Le Wi-Fi reste actif.'**
  String get bluetoothFailed;

  /// No description provided for @hostingOn.
  ///
  /// In fr, this message translates to:
  /// **'Salon visible en {tech}'**
  String hostingOn(String tech);

  /// No description provided for @navPlay.
  ///
  /// In fr, this message translates to:
  /// **'Jouer'**
  String get navPlay;

  /// No description provided for @navCommunity.
  ///
  /// In fr, this message translates to:
  /// **'Communauté'**
  String get navCommunity;

  /// No description provided for @navTournaments.
  ///
  /// In fr, this message translates to:
  /// **'Tournois'**
  String get navTournaments;

  /// No description provided for @navChallenges.
  ///
  /// In fr, this message translates to:
  /// **'Défis'**
  String get navChallenges;

  /// No description provided for @tabStats.
  ///
  /// In fr, this message translates to:
  /// **'Stats'**
  String get tabStats;

  /// No description provided for @tabTrophies.
  ///
  /// In fr, this message translates to:
  /// **'Trophées'**
  String get tabTrophies;

  /// No description provided for @tabHistory.
  ///
  /// In fr, this message translates to:
  /// **'Historique'**
  String get tabHistory;

  /// No description provided for @tabMissions.
  ///
  /// In fr, this message translates to:
  /// **'Missions'**
  String get tabMissions;

  /// No description provided for @tabDaily.
  ///
  /// In fr, this message translates to:
  /// **'Défi du jour'**
  String get tabDaily;

  /// No description provided for @tabRankings.
  ///
  /// In fr, this message translates to:
  /// **'Classements'**
  String get tabRankings;

  /// No description provided for @tabFriends.
  ///
  /// In fr, this message translates to:
  /// **'Amis'**
  String get tabFriends;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get settingsTitle;

  /// No description provided for @settingsSound.
  ///
  /// In fr, this message translates to:
  /// **'Sons et vibrations'**
  String get settingsSound;

  /// No description provided for @settingsServer.
  ///
  /// In fr, this message translates to:
  /// **'Serveur en ligne'**
  String get settingsServer;

  /// No description provided for @settingsAbout.
  ///
  /// In fr, this message translates to:
  /// **'Barème et à propos'**
  String get settingsAbout;

  /// No description provided for @playModes.
  ///
  /// In fr, this message translates to:
  /// **'Modes de jeu'**
  String get playModes;

  /// No description provided for @onlineHubTitle.
  ///
  /// In fr, this message translates to:
  /// **'Jouer en ligne'**
  String get onlineHubTitle;

  /// No description provided for @onlineHubStrangers.
  ///
  /// In fr, this message translates to:
  /// **'Contre des inconnus'**
  String get onlineHubStrangers;

  /// No description provided for @onlineHubStrangersDesc.
  ///
  /// In fr, this message translates to:
  /// **'On te trouve une partie tout de suite'**
  String get onlineHubStrangersDesc;

  /// No description provided for @onlineHubPrivate.
  ///
  /// In fr, this message translates to:
  /// **'Salon privé'**
  String get onlineHubPrivate;

  /// No description provided for @onlineHubPrivateDesc.
  ///
  /// In fr, this message translates to:
  /// **'Crée ta partie et invite tes amis'**
  String get onlineHubPrivateDesc;

  /// No description provided for @onlineHubJoin.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre avec un code'**
  String get onlineHubJoin;

  /// No description provided for @onlineHubJoinDesc.
  ///
  /// In fr, this message translates to:
  /// **'Tu as reçu un code de 6 caractères'**
  String get onlineHubJoinDesc;

  /// No description provided for @onlineHubTeams.
  ///
  /// In fr, this message translates to:
  /// **'Par équipes'**
  String get onlineHubTeams;

  /// No description provided for @onlineHubTeamsDesc.
  ///
  /// In fr, this message translates to:
  /// **'2 équipes, les points s\'additionnent'**
  String get onlineHubTeamsDesc;

  /// No description provided for @wizPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Précédent'**
  String get wizPrevious;

  /// No description provided for @wizContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get wizContinue;

  /// No description provided for @wizStepOf.
  ///
  /// In fr, this message translates to:
  /// **'Étape {current} sur {total}'**
  String wizStepOf(int current, int total);

  /// No description provided for @wizRecap.
  ///
  /// In fr, this message translates to:
  /// **'Récapitulatif'**
  String get wizRecap;

  /// No description provided for @wizRecapIntro.
  ///
  /// In fr, this message translates to:
  /// **'Vérifie avant de lancer.'**
  String get wizRecapIntro;

  /// No description provided for @wizCategoriesQ.
  ///
  /// In fr, this message translates to:
  /// **'Quelles catégories ?'**
  String get wizCategoriesQ;

  /// No description provided for @wizCategoriesHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisis un pack ou compose le tien.'**
  String get wizCategoriesHint;

  /// No description provided for @wizRulesQ.
  ///
  /// In fr, this message translates to:
  /// **'Les règles du jeu'**
  String get wizRulesQ;

  /// No description provided for @wizOpponentsQ.
  ///
  /// In fr, this message translates to:
  /// **'Contre qui ?'**
  String get wizOpponentsQ;

  /// No description provided for @wizTypeQ.
  ///
  /// In fr, this message translates to:
  /// **'Quel type de partie ?'**
  String get wizTypeQ;

  /// No description provided for @wizNameQ.
  ///
  /// In fr, this message translates to:
  /// **'Comment s\'appelle ton tournoi ?'**
  String get wizNameQ;

  /// No description provided for @wizSizeQ.
  ///
  /// In fr, this message translates to:
  /// **'Combien de joueurs ?'**
  String get wizSizeQ;

  /// No description provided for @wizPseudoQ.
  ///
  /// In fr, this message translates to:
  /// **'Comment t\'appelles-tu ?'**
  String get wizPseudoQ;

  /// No description provided for @wizAvatarQ.
  ///
  /// In fr, this message translates to:
  /// **'Choisis ton avatar'**
  String get wizAvatarQ;

  /// No description provided for @wizReadyQ.
  ///
  /// In fr, this message translates to:
  /// **'Tout est prêt !'**
  String get wizReadyQ;

  /// No description provided for @wizTimerQ.
  ///
  /// In fr, this message translates to:
  /// **'Combien de temps par manche ?'**
  String get wizTimerQ;

  /// No description provided for @wizRoundsQ.
  ///
  /// In fr, this message translates to:
  /// **'Combien de manches ?'**
  String get wizRoundsQ;

  /// No description provided for @wizOpponentsHint.
  ///
  /// In fr, this message translates to:
  /// **'Les IA jouent à ton niveau.'**
  String get wizOpponentsHint;

  /// No description provided for @presetClassic.
  ///
  /// In fr, this message translates to:
  /// **'Classique'**
  String get presetClassic;

  /// No description provided for @presetTravel.
  ///
  /// In fr, this message translates to:
  /// **'Voyage'**
  String get presetTravel;

  /// No description provided for @presetPop.
  ///
  /// In fr, this message translates to:
  /// **'Culture pop'**
  String get presetPop;

  /// No description provided for @presetSport.
  ///
  /// In fr, this message translates to:
  /// **'Sport'**
  String get presetSport;

  /// No description provided for @presetExpress.
  ///
  /// In fr, this message translates to:
  /// **'Express'**
  String get presetExpress;

  /// No description provided for @presetCustom.
  ///
  /// In fr, this message translates to:
  /// **'Sur mesure'**
  String get presetCustom;

  /// No description provided for @typeClassicDesc.
  ///
  /// In fr, this message translates to:
  /// **'Chacun pour soi'**
  String get typeClassicDesc;

  /// No description provided for @typeTeamsDesc.
  ///
  /// In fr, this message translates to:
  /// **'2 équipes, les points s\'additionnent'**
  String get typeTeamsDesc;

  /// No description provided for @continueSetup.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre là où tu t\'étais arrêté ?'**
  String get continueSetup;

  /// No description provided for @loading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get loading;

  /// No description provided for @needOnline.
  ///
  /// In fr, this message translates to:
  /// **'Connecte-toi au serveur pour accéder à cette section.'**
  String get needOnline;

  /// No description provided for @connect.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get connect;

  /// No description provided for @noHistoryAction.
  ///
  /// In fr, this message translates to:
  /// **'Lancer une partie'**
  String get noHistoryAction;

  /// No description provided for @noFriendsAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un ami'**
  String get noFriendsAction;

  /// No description provided for @noTournamentsAction.
  ///
  /// In fr, this message translates to:
  /// **'Créer un tournoi'**
  String get noTournamentsAction;

  /// No description provided for @noEntriesAction.
  ///
  /// In fr, this message translates to:
  /// **'Jouer en ligne'**
  String get noEntriesAction;

  /// No description provided for @tournamentLeaveConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Quitter ce tournoi ?'**
  String get tournamentLeaveConfirm;

  /// No description provided for @profileSetup.
  ///
  /// In fr, this message translates to:
  /// **'Configurer mon profil'**
  String get profileSetup;

  /// No description provided for @wizModeTeams.
  ///
  /// In fr, this message translates to:
  /// **'Équipes'**
  String get wizModeTeams;

  /// No description provided for @wizModeSolo.
  ///
  /// In fr, this message translates to:
  /// **'Chacun pour soi'**
  String get wizModeSolo;

  /// No description provided for @dailyAlreadyPlayed.
  ///
  /// In fr, this message translates to:
  /// **'Défi déjà joué aujourd\'hui. Tu peux rejouer pour améliorer ton score.'**
  String get dailyAlreadyPlayed;

  /// No description provided for @messages.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @friendsMenu.
  ///
  /// In fr, this message translates to:
  /// **'Amis'**
  String get friendsMenu;

  /// No description provided for @newMessage.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau message'**
  String get newMessage;

  /// No description provided for @pickFriend.
  ///
  /// In fr, this message translates to:
  /// **'Choisis un ami'**
  String get pickFriend;

  /// No description provided for @noConversations.
  ///
  /// In fr, this message translates to:
  /// **'Aucune conversation'**
  String get noConversations;

  /// No description provided for @noConversationsHint.
  ///
  /// In fr, this message translates to:
  /// **'Cherche un joueur par son pseudo pour discuter.'**
  String get noConversationsHint;

  /// No description provided for @noMessagesYet.
  ///
  /// In fr, this message translates to:
  /// **'Dis bonjour !'**
  String get noMessagesYet;

  /// No description provided for @typeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Écris un message…'**
  String get typeMessage;

  /// No description provided for @voiceMessage.
  ///
  /// In fr, this message translates to:
  /// **'Message vocal'**
  String get voiceMessage;

  /// No description provided for @recordingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement…'**
  String get recordingTitle;

  /// No description provided for @recordingHint.
  ///
  /// In fr, this message translates to:
  /// **'Touche le micro pour envoyer, la corbeille pour annuler.'**
  String get recordingHint;

  /// No description provided for @micPermission.
  ///
  /// In fr, this message translates to:
  /// **'Autorise le micro pour envoyer des messages vocaux.'**
  String get micPermission;

  /// No description provided for @sendFailed.
  ///
  /// In fr, this message translates to:
  /// **'Message non envoyé. Réessaie.'**
  String get sendFailed;

  /// No description provided for @voiceUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Les messages vocaux ne sont pas disponibles ici.'**
  String get voiceUnavailable;

  /// No description provided for @notFriendsChat.
  ///
  /// In fr, this message translates to:
  /// **'Seuls tes amis peuvent t\'écrire.'**
  String get notFriendsChat;

  /// No description provided for @addFriendsFirst.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute des amis pour discuter avec eux.'**
  String get addFriendsFirst;

  /// No description provided for @addFriendsAction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter des amis'**
  String get addFriendsAction;

  /// No description provided for @wizCountryQ.
  ///
  /// In fr, this message translates to:
  /// **'De quel pays viens-tu ?'**
  String get wizCountryQ;

  /// No description provided for @wizCountryHint.
  ///
  /// In fr, this message translates to:
  /// **'Ton drapeau s\'affiche dans les classements par pays.'**
  String get wizCountryHint;

  /// No description provided for @searchCountry.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un pays'**
  String get searchCountry;

  /// No description provided for @changeCountry.
  ///
  /// In fr, this message translates to:
  /// **'Changer de pays'**
  String get changeCountry;

  /// No description provided for @noCountryFound.
  ///
  /// In fr, this message translates to:
  /// **'Aucun pays trouvé'**
  String get noCountryFound;

  /// No description provided for @yourCountry.
  ///
  /// In fr, this message translates to:
  /// **'Ton pays'**
  String get yourCountry;

  /// No description provided for @searchPlayer.
  ///
  /// In fr, this message translates to:
  /// **'Chercher un joueur'**
  String get searchPlayer;

  /// No description provided for @searchPlayerHint.
  ///
  /// In fr, this message translates to:
  /// **'Pseudo du joueur (2 lettres minimum)'**
  String get searchPlayerHint;

  /// No description provided for @noPlayerFound.
  ///
  /// In fr, this message translates to:
  /// **'Aucun joueur trouvé'**
  String get noPlayerFound;

  /// No description provided for @yourFriends.
  ///
  /// In fr, this message translates to:
  /// **'Tes amis'**
  String get yourFriends;

  /// No description provided for @writeTo.
  ///
  /// In fr, this message translates to:
  /// **'Écrire'**
  String get writeTo;

  /// No description provided for @findByNickname.
  ///
  /// In fr, this message translates to:
  /// **'Chercher par pseudo'**
  String get findByNickname;

  /// No description provided for @orFriendCode.
  ///
  /// In fr, this message translates to:
  /// **'Ou avec un code ami'**
  String get orFriendCode;

  /// No description provided for @sendRequest.
  ///
  /// In fr, this message translates to:
  /// **'Demander en ami'**
  String get sendRequest;

  /// No description provided for @requestSent.
  ///
  /// In fr, this message translates to:
  /// **'Demande envoyée'**
  String get requestSent;

  /// No description provided for @noRequests.
  ///
  /// In fr, this message translates to:
  /// **'Aucune demande en attente.'**
  String get noRequests;

  /// No description provided for @tabRequests.
  ///
  /// In fr, this message translates to:
  /// **'Demandes'**
  String get tabRequests;

  /// No description provided for @tabAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get tabAdd;

  /// No description provided for @lbWeek.
  ///
  /// In fr, this message translates to:
  /// **'Semaine'**
  String get lbWeek;

  /// No description provided for @lbMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois'**
  String get lbMonth;

  /// No description provided for @lbYear.
  ///
  /// In fr, this message translates to:
  /// **'Année'**
  String get lbYear;

  /// No description provided for @photoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ma photo'**
  String get photoTitle;

  /// No description provided for @photoGallery.
  ///
  /// In fr, this message translates to:
  /// **'Galerie'**
  String get photoGallery;

  /// No description provided for @photoCamera.
  ///
  /// In fr, this message translates to:
  /// **'Appareil photo'**
  String get photoCamera;

  /// No description provided for @photoFailed.
  ///
  /// In fr, this message translates to:
  /// **'Photo non envoyée. Réessaie.'**
  String get photoFailed;

  /// No description provided for @faceToFace.
  ///
  /// In fr, this message translates to:
  /// **'Face à face'**
  String get faceToFace;

  /// No description provided for @faceToFaceEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Joue en ligne pour voir tes duels contre les autres joueurs.'**
  String get faceToFaceEmpty;

  /// No description provided for @headToHeadLine.
  ///
  /// In fr, this message translates to:
  /// **'{games} parties · {wins} V · {losses} D'**
  String headToHeadLine(int games, int wins, int losses);

  /// No description provided for @voiceJoin.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre le chat vocal'**
  String get voiceJoin;

  /// No description provided for @voiceMute.
  ///
  /// In fr, this message translates to:
  /// **'Couper le micro'**
  String get voiceMute;

  /// No description provided for @voiceUnmute.
  ///
  /// In fr, this message translates to:
  /// **'Réactiver le micro'**
  String get voiceUnmute;

  /// No description provided for @accountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Crée ton compte'**
  String get accountTitle;

  /// No description provided for @accountSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Tu joues avec un compte temporaire. Crée un compte pour débloquer :'**
  String get accountSubtitle;

  /// No description provided for @accountPerkMessages.
  ///
  /// In fr, this message translates to:
  /// **'Messages écrits et vocaux'**
  String get accountPerkMessages;

  /// No description provided for @accountPerkVoice.
  ///
  /// In fr, this message translates to:
  /// **'Chat vocal pendant les parties'**
  String get accountPerkVoice;

  /// No description provided for @accountPerkFriends.
  ///
  /// In fr, this message translates to:
  /// **'Amis et recherche de joueurs'**
  String get accountPerkFriends;

  /// No description provided for @accountPerkPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ta photo de profil'**
  String get accountPerkPhoto;

  /// No description provided for @accountPerkSave.
  ///
  /// In fr, this message translates to:
  /// **'Ta progression sur tous tes appareils'**
  String get accountPerkSave;

  /// No description provided for @signInGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get signInGoogle;

  /// No description provided for @signInFacebook.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Facebook'**
  String get signInFacebook;

  /// No description provided for @signInApple.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Apple'**
  String get signInApple;

  /// No description provided for @signInDiscord.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Discord'**
  String get signInDiscord;

  /// No description provided for @signInEmail.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec un e-mail'**
  String get signInEmail;

  /// No description provided for @emailLabel.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get emailLabel;

  /// No description provided for @passwordHint.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe (8 caractères minimum)'**
  String get passwordHint;

  /// No description provided for @createAccountBtn.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get createAccountBtn;

  /// No description provided for @signInBtn.
  ///
  /// In fr, this message translates to:
  /// **'Me connecter'**
  String get signInBtn;

  /// No description provided for @haveAccount.
  ///
  /// In fr, this message translates to:
  /// **'J\'ai déjà un compte'**
  String get haveAccount;

  /// No description provided for @signInCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Connexion annulée.'**
  String get signInCancelled;

  /// No description provided for @invalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'E-mail ou mot de passe incorrect.'**
  String get invalidCredentials;

  /// No description provided for @tempAccountBanner.
  ///
  /// In fr, this message translates to:
  /// **'Compte temporaire'**
  String get tempAccountBanner;

  /// No description provided for @tempAccountHint.
  ///
  /// In fr, this message translates to:
  /// **'Crée un compte pour débloquer messages, appels et amis.'**
  String get tempAccountHint;

  /// No description provided for @createAccountAction.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccountAction;

  /// No description provided for @accountRequired.
  ///
  /// In fr, this message translates to:
  /// **'Compte requis'**
  String get accountRequired;

  /// No description provided for @accountRequiredHint.
  ///
  /// In fr, this message translates to:
  /// **'Crée un compte pour utiliser cette fonction.'**
  String get accountRequiredHint;

  /// No description provided for @contestVoting.
  ///
  /// In fr, this message translates to:
  /// **'Vote en cours'**
  String get contestVoting;

  /// No description provided for @contestAccepted.
  ///
  /// In fr, this message translates to:
  /// **'Mot accepté par vote'**
  String get contestAccepted;

  /// No description provided for @voteTally.
  ///
  /// In fr, this message translates to:
  /// **'{yes} pour · {no} contre'**
  String voteTally(int yes, int no);

  /// No description provided for @accountBonus.
  ///
  /// In fr, this message translates to:
  /// **'Compte créé ! +{xp} XP offerts'**
  String accountBonus(int xp);

  /// No description provided for @welcomeTitle2.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur Petit Bac'**
  String get welcomeTitle2;

  /// No description provided for @welcomeSub.
  ///
  /// In fr, this message translates to:
  /// **'Crée un compte pour garder ta progression et parler avec tes amis, ou joue tout de suite.'**
  String get welcomeSub;

  /// No description provided for @playWithoutAccount.
  ///
  /// In fr, this message translates to:
  /// **'Jouer sans compte'**
  String get playWithoutAccount;

  /// No description provided for @settingsAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get settingsAccount;

  /// No description provided for @accountLinked.
  ///
  /// In fr, this message translates to:
  /// **'Lié'**
  String get accountLinked;

  /// No description provided for @accountLink.
  ///
  /// In fr, this message translates to:
  /// **'Lier'**
  String get accountLink;

  /// No description provided for @accountEmailNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun e-mail'**
  String get accountEmailNone;

  /// No description provided for @accountEmailAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get accountEmailAdd;

  /// No description provided for @accountManage.
  ///
  /// In fr, this message translates to:
  /// **'Gérer mon compte'**
  String get accountManage;

  /// No description provided for @saveProgressTitle.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde ta progression'**
  String get saveProgressTitle;

  /// No description provided for @saveProgressHint.
  ///
  /// In fr, this message translates to:
  /// **'Crée un compte : tes parties suivent ton compte, + de quoi écrire à tes amis. +{xp} XP offerts !'**
  String saveProgressHint(int xp);

  /// No description provided for @accountSubtitleNew.
  ///
  /// In fr, this message translates to:
  /// **'Crée ton compte pour débloquer :'**
  String get accountSubtitleNew;

  /// No description provided for @categoriesPickEach.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une par une'**
  String get categoriesPickEach;

  /// No description provided for @tabDuels.
  ///
  /// In fr, this message translates to:
  /// **'Duels'**
  String get tabDuels;

  /// No description provided for @tabOnlineChallenges.
  ///
  /// In fr, this message translates to:
  /// **'Défis'**
  String get tabOnlineChallenges;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'fr', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
