// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Petit Bac';

  @override
  String get tagline => 'El juego de las palabras';

  @override
  String get welcomeTitle => '¡Bienvenido!';

  @override
  String get choosePseudo => 'Elige tu apodo';

  @override
  String get pseudoHint => 'Apodo';

  @override
  String get chooseAvatar => 'Elige tu avatar';

  @override
  String get letsGo => '¡Vamos!';

  @override
  String get navHome => 'Inicio';

  @override
  String get navRanking => 'Ranking';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navSettings => 'Ajustes';

  @override
  String hello(String name) {
    return 'Hola $name 👋';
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
  String get quickPlay => 'Jugar';

  @override
  String get quickPlaySub => 'Partida rápida contra 3 jugadores IA';

  @override
  String get gameModes => 'Modos de juego';

  @override
  String get onlineSection => 'En línea';

  @override
  String get modeClassic => 'Clásico';

  @override
  String get modeClassicDesc => 'Tú contra 1 a 5 jugadores IA';

  @override
  String get modeDuel => 'Duelo';

  @override
  String get modeDuelDesc => 'Uno contra uno, gana el mejor';

  @override
  String get modeRoyale => 'Battle Royale';

  @override
  String get modeRoyaleDesc => 'El último de cada ronda queda eliminado';

  @override
  String get modeSurvival => 'Supervivencia';

  @override
  String get modeSurvivalDesc => 'Sin errores, el reloj se acorta';

  @override
  String get modeDaily => 'Reto del día';

  @override
  String get modeDailyDesc => 'Misma letra y categorías para todos';

  @override
  String dailyDone(int score) {
    return 'Hecho hoy: $score pts';
  }

  @override
  String get createRoom => 'Crear partida privada';

  @override
  String get joinRoom => 'Unirse con un código';

  @override
  String get playStrangers => 'Jugar contra desconocidos';

  @override
  String get teamMode => 'Equipos';

  @override
  String get tournament => 'Torneo';

  @override
  String get comingSoon => 'Pronto';

  @override
  String get onlineSoonTitle => 'Multijugador en línea';

  @override
  String get onlineSoonBody =>
      'Las partidas en línea con amigos llegan pronto. Mientras tanto, ¡entrena contra la IA!';

  @override
  String get ok => 'OK';

  @override
  String get setupTitle => 'Preparar partida';

  @override
  String get categories => 'Categorías';

  @override
  String categoriesCount(int count) {
    return '$count seleccionadas';
  }

  @override
  String get addCategory => 'Crear categoría';

  @override
  String get customCategoryHint => 'Ej.: Instrumento musical';

  @override
  String get customCategoryNote =>
      'Las categorías personalizadas no están en el diccionario: impugna tus respuestas para validarlas.';

  @override
  String get add => 'Añadir';

  @override
  String get cancel => 'Cancelar';

  @override
  String get timer => 'Cronómetro';

  @override
  String seconds(int count) {
    return '$count s';
  }

  @override
  String get roundsLabel => 'Rondas';

  @override
  String get opponents => 'Rivales IA';

  @override
  String get difficulty => 'Dificultad';

  @override
  String get diffEasy => 'Fácil';

  @override
  String get diffMedium => 'Medio';

  @override
  String get diffHard => 'Difícil';

  @override
  String get hardLetters => 'Excluir K, Q, W, X, Y, Z';

  @override
  String get startGame => 'Empezar partida';

  @override
  String get minCategories => 'Elige al menos 3 categorías';

  @override
  String roundOf(int current, int total) {
    return 'Ronda $current/$total';
  }

  @override
  String roundN(int current) {
    return 'Ronda $current';
  }

  @override
  String get drawingLetter => 'Sorteando la letra…';

  @override
  String get theLetterIs => 'La letra es';

  @override
  String get stop => 'STOP';

  @override
  String get fillAll => 'Rellena todas las casillas para decir STOP';

  @override
  String saidStop(String name) {
    return '¡$name dijo STOP!';
  }

  @override
  String get youSaidStop => '¡Dijiste STOP!';

  @override
  String get timeUp => '¡Se acabó el tiempo!';

  @override
  String botFinished(String name) {
    return '$name terminó';
  }

  @override
  String get roundResults => 'Resultados de la ronda';

  @override
  String get statusUnique => 'Única';

  @override
  String get statusShared => 'Repetida';

  @override
  String get statusEmpty => 'Vacía';

  @override
  String get statusWrongLetter => 'Letra incorrecta';

  @override
  String get statusUnknown => 'Desconocida';

  @override
  String get contest => 'Impugnar';

  @override
  String get contested => 'Validada tras impugnación';

  @override
  String correctedTo(String word) {
    return 'Corregido: $word';
  }

  @override
  String get roundRanking => 'Ronda';

  @override
  String get overall => 'Total';

  @override
  String points(int count) {
    return '$count pts';
  }

  @override
  String get nextRound => 'Siguiente ronda';

  @override
  String get seeResults => 'Ver resultados';

  @override
  String willBeEliminated(String name) {
    return '$name será eliminado';
  }

  @override
  String get youWillBeEliminated => 'Eres el último: ¡eliminado!';

  @override
  String get survivalFailed => 'Un error… la supervivencia termina aquí.';

  @override
  String get survivalOk => '¡Sin fallos! Siguiente ronda, menos tiempo.';

  @override
  String get gameOver => 'Fin de la partida';

  @override
  String get victory => '¡Victoria!';

  @override
  String rankLabel(int rank, int total) {
    return 'Puesto $rank de $total';
  }

  @override
  String survivedRounds(int count) {
    return '$count rondas superadas';
  }

  @override
  String xpGained(int count) {
    return '+$count XP';
  }

  @override
  String get newTrophies => 'Nuevos trofeos';

  @override
  String get playAgain => 'Jugar otra vez';

  @override
  String get backHome => 'Inicio';

  @override
  String get quitTitle => '¿Salir de la partida?';

  @override
  String get quitBody => 'Perderás tu progreso.';

  @override
  String get quit => 'Salir';

  @override
  String get othersAnswers => 'Respuestas de los demás';

  @override
  String get stats => 'Estadísticas';

  @override
  String get statGames => 'Partidas';

  @override
  String get statWins => 'Victorias';

  @override
  String get statWinRate => '% victorias';

  @override
  String get statPoints => 'Puntos totales';

  @override
  String get statBest => 'Mejor puntuación';

  @override
  String get statWords => 'Palabras válidas';

  @override
  String get statUnique => 'Palabras únicas';

  @override
  String get statSurvival => 'Récord supervivencia';

  @override
  String get history => 'Historial';

  @override
  String get noHistory => 'Aún no hay partidas. ¡Anímate!';

  @override
  String get trophiesTitle => 'Trofeos';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get save => 'Guardar';

  @override
  String get personalRecords => 'Récords personales';

  @override
  String get globalSoon =>
      'Rankings mundial, por país y temporadas: pronto en línea';

  @override
  String get language => 'Idioma';

  @override
  String get languageNote =>
      'El idioma también elige el diccionario del juego.';

  @override
  String get systemLanguage => 'Idioma del teléfono';

  @override
  String get sound => 'Sonidos';

  @override
  String get vibrations => 'Vibración';

  @override
  String get scoringRules => 'Puntuación';

  @override
  String get ruleUnique => 'Respuesta correcta y única';

  @override
  String get ruleShared => 'Misma respuesta que otro jugador';

  @override
  String get ruleInvalid => 'Respuesta incorrecta o vacía';

  @override
  String get ruleContest => 'Respuesta impugnada y validada';

  @override
  String get about => 'Acerca de';

  @override
  String get aboutBody =>
      'Diccionario integrado con corrección de erratas. Versión 1.0';

  @override
  String get resetProgress => 'Restablecer';

  @override
  String get trophyFirstGame => 'Primera partida';

  @override
  String get trophyFirstWin => 'Primera victoria';

  @override
  String get trophyTenWins => '10 victorias';

  @override
  String get trophyHundredWords => '100 palabras válidas';

  @override
  String get trophyPerfectRound => 'Ronda perfecta';

  @override
  String get trophySpeedy => 'Rápido como un rayo';

  @override
  String get trophySurvivor5 => 'Superviviente: 5 rondas';

  @override
  String get trophySurvivor10 => 'Superviviente: 10 rondas';

  @override
  String get trophyRoyaleWin => 'Campeón Battle Royale';

  @override
  String get trophyLevel5 => 'Nivel 5';

  @override
  String get trophyDailyPlayer => 'Reto del día superado';

  @override
  String get dailyAlreadyPlayed =>
      'Ya jugaste hoy. Repite para mejorar tu puntuación.';
}
