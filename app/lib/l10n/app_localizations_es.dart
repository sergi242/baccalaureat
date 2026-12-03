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
    return '¡Hola $name!';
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
  String get fullAlphabet => 'Partida completa (A → Z)';

  @override
  String get fullAlphabetDesc => '26 rondas, cada letra del alfabeto una vez';

  @override
  String get myCategories => 'Mis categorías';

  @override
  String get myCategoriesNote =>
      'Se añaden a la cuadrícula. Las respuestas validadas por impugnación se recuerdan y la IA las usa después.';

  @override
  String get noCustomCategories => 'Aún no hay categorías personalizadas.';

  @override
  String learnedCount(int count) {
    return '$count palabras aprendidas';
  }

  @override
  String get delete => 'Eliminar';

  @override
  String get onlineConnecting => 'Conectando al servidor…';

  @override
  String get onlineError =>
      'Servidor inaccesible. Revisa tu conexión o la dirección del servidor en Ajustes.';

  @override
  String get retry => 'Reintentar';

  @override
  String get chooseCountry => 'Tu país (para el ranking por país)';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get roomCodeHint => 'Código de 6 caracteres';

  @override
  String get join => 'Unirse';

  @override
  String get friends => 'Amigos';

  @override
  String get leaderboards => 'Rankings';

  @override
  String get teamsToggle => 'Equipos (2 contra 2 o más)';

  @override
  String get maxPlayers => 'Jugadores máx.';

  @override
  String get create => 'Crear';

  @override
  String get roomCode => 'Código de la partida';

  @override
  String get codeCopied => '¡Código copiado!';

  @override
  String playersCount(int count, int max) {
    return '$count/$max jugadores';
  }

  @override
  String get host => 'Anfitrión';

  @override
  String get needTwoPlayers => 'Se necesitan al menos 2 jugadores';

  @override
  String get waitingHost => 'Esperando al anfitrión…';

  @override
  String get publicAutostart => 'Buscando jugadores… la partida empieza sola.';

  @override
  String get invite => 'Invitar';

  @override
  String inviteSent(String name) {
    return 'Invitación enviada a $name';
  }

  @override
  String invitationFrom(String name) {
    return '$name te invita a jugar';
  }

  @override
  String get chat => 'Chat';

  @override
  String get chatHint => 'Escribe un mensaje…';

  @override
  String get noMessages => 'Aún no hay mensajes.';

  @override
  String teamN(int current) {
    return 'Equipo $current';
  }

  @override
  String get waitingAnswers => 'Recogiendo respuestas…';

  @override
  String get accept => 'Aceptar';

  @override
  String get reject => 'Rechazar';

  @override
  String get contestOpen => 'Impugnada: ¡voten!';

  @override
  String get contestRejected => 'Palabra rechazada por voto';

  @override
  String votes(int yes, int no) {
    return 'Sí $yes · No $no';
  }

  @override
  String get lbGlobal => 'Mundo';

  @override
  String get lbCountry => 'Mi país';

  @override
  String get lbSeason => 'Temporada';

  @override
  String get lbAllTime => 'Histórico';

  @override
  String yourRank(int rank) {
    return 'Tu puesto: $rank';
  }

  @override
  String get noEntries => 'Nadie todavía. ¡Juega una partida en línea!';

  @override
  String winsGames(int wins, int count) {
    return '$wins V · $count partidas';
  }

  @override
  String get myFriendCode => 'Mi código de amigo';

  @override
  String get addFriend => 'Añadir amigo';

  @override
  String get friendCodeHint => 'Código de tu amigo';

  @override
  String get requests => 'Solicitudes';

  @override
  String get pendingSent => 'Pendientes';

  @override
  String versus(int count, int wins, int losses) {
    return '$count partidas juntos · $wins V – $losses D';
  }

  @override
  String get noFriends => 'Añade a tus amigos con su código.';

  @override
  String get friendAdded => '¡Solicitud enviada!';

  @override
  String get serverUrl => 'Servidor en línea';

  @override
  String get errGameStarted => 'La partida ya empezó.';

  @override
  String get errRoomFull => 'Esta sala está llena.';

  @override
  String get errNotFound => 'Código no encontrado.';

  @override
  String get errGeneric => 'Ups, algo falló. Inténtalo de nuevo.';

  @override
  String playerJoined(String name) {
    return '$name se unió';
  }

  @override
  String playerLeft(String name) {
    return '$name se fue';
  }

  @override
  String get leaveRoom => 'Salir de la sala';

  @override
  String teamWins(int current) {
    return '¡Gana el equipo $current!';
  }

  @override
  String get onlineGame => 'Partida en línea';

  @override
  String get submittedWaiting => 'Respuestas enviadas. Esperando a los demás…';

  @override
  String get modeOnline => 'En línea';

  @override
  String get modeOnlineDesc => 'Partida contra jugadores reales';

  @override
  String get modeNearby => 'Cerca';

  @override
  String get modeNearbyDesc => 'Partida con la gente a tu alrededor';

  @override
  String get duelRoom => 'Duel Room';

  @override
  String get duelRoomDesc => 'Juega con la gente de alrededor, sin internet';

  @override
  String get nearbySearching => 'Buscando jugadores cerca…';

  @override
  String get nearbyHint =>
      'Conéctense al mismo Wi-Fi o al punto de acceso de uno de los teléfonos. No hace falta internet.';

  @override
  String get hostRoom => 'Crear una sala aquí';

  @override
  String get joinByIp => 'Unirse por dirección';

  @override
  String get ipHint => 'Dirección (ej.: 192.168.1.20)';

  @override
  String yourAddress(String ip) {
    return 'Dirección de esta sala: $ip';
  }

  @override
  String get nearbyUnsupported => 'El juego cercano no está disponible aquí.';

  @override
  String get tapToJoin => 'Toca una sala para unirte';

  @override
  String get you => 'Tú';

  @override
  String get vs => 'Vs.';

  @override
  String get challenges => 'Retos';

  @override
  String get dailyMissions => 'Misiones del día';

  @override
  String missionPlay(int count) {
    return 'Juega $count partidas';
  }

  @override
  String missionWin(int count) {
    return 'Gana $count partida';
  }

  @override
  String missionValid(int count) {
    return 'Encuentra $count palabras válidas';
  }

  @override
  String missionUnique(int count) {
    return 'Encuentra $count palabras únicas';
  }

  @override
  String get missionPerfect => 'Haz una ronda perfecta';

  @override
  String missionStop(int count) {
    return 'Di STOP primero $count veces';
  }

  @override
  String get missionMulti => 'Juega una partida en línea o cercana';

  @override
  String missionSurvival(int count) {
    return 'Supera $count rondas en Supervivencia';
  }

  @override
  String get missionFull => 'Termina una partida completa A → Z';

  @override
  String get claim => 'Reclamar';

  @override
  String get claimed => 'Reclamado';

  @override
  String get onlineDaily => 'Reto diario clasificado';

  @override
  String get onlineDailyDesc =>
      'Misma letra para todo el mundo. Un intento, ranking por país.';

  @override
  String dailyPlayers(int count) {
    return '$count jugadores hoy';
  }

  @override
  String get playNow => 'Jugar ahora';

  @override
  String yourScore(int score) {
    return 'Tu puntuación: $score pts';
  }

  @override
  String get dailyRules =>
      '10 pts por respuesta correcta + 1 pt por segundo restante';

  @override
  String get lbCountries => 'Países';

  @override
  String get lbToday => 'Reto del día';

  @override
  String playersN(int count) {
    return '$count jugadores';
  }

  @override
  String get seeRanking => 'Ver el ranking';

  @override
  String get send => 'Enviar';

  @override
  String get localGame => 'Partida local';

  @override
  String get soloDaily => 'Reto diario en solitario';

  @override
  String get bracket => 'Cuadro';

  @override
  String get tournaments => 'Torneos';

  @override
  String get createTournament => 'Crear un torneo';

  @override
  String get joinTournament => 'Unirse con un código';

  @override
  String get tournamentName => 'Nombre del torneo';

  @override
  String get tournamentRules =>
      'Eliminación directa 1 contra 1. Cada partido son 3 rondas. Empate: ronda decisiva y luego el mejor cabeza de serie.';

  @override
  String get tournamentCode => 'Código del torneo';

  @override
  String get tournamentStart => 'Empezar el torneo';

  @override
  String get needThreePlayers => 'Se necesitan al menos 3 jugadores';

  @override
  String get errTournamentStarted => 'Este torneo ya empezó.';

  @override
  String get errTournamentFull => 'Este torneo está completo.';

  @override
  String get tournamentRegistering => 'Inscripciones abiertas';

  @override
  String get tournamentRunning => 'En curso';

  @override
  String get tournamentFinished => 'Terminado';

  @override
  String get noTournaments => 'Aún no hay torneos. ¡Crea uno!';

  @override
  String get roundFinal => 'Final';

  @override
  String get roundSemi => 'Semifinales';

  @override
  String get roundQuarter => 'Cuartos de final';

  @override
  String roundNumber(int current) {
    return 'Ronda $current';
  }

  @override
  String get matchReady => '¡Tu partido está listo!';

  @override
  String get playMatch => 'Jugar el partido';

  @override
  String matchDeadline(int count) {
    return 'Únete en $count s o pierdes';
  }

  @override
  String get matchWaiting => 'Esperando a tu rival…';

  @override
  String get matchPending => 'Próximamente';

  @override
  String youAreEliminated(int current) {
    return 'Eliminado en la ronda $current';
  }

  @override
  String get youAreChampion => '¡Eres el campeón!';

  @override
  String championName(String name) {
    return 'Campeón: $name';
  }

  @override
  String get resultBye => 'Pase directo';

  @override
  String get resultForfeit => 'Abandono';

  @override
  String get resultWalkover => 'Incomparecencia';

  @override
  String get resultTiebreak => 'Desempate';

  @override
  String seedN(int current) {
    return 'Cabeza de serie $current';
  }

  @override
  String get backToBracket => 'Volver al cuadro';

  @override
  String nextRoundAuto(int count) {
    return 'Siguiente ronda en $count s';
  }

  @override
  String get suddenDeath => 'Ronda decisiva';

  @override
  String get tournamentMatch => 'Partido de torneo';

  @override
  String get leaveTournament => 'Salir del torneo';

  @override
  String get tournamentMatchLoser =>
      '¡Qué lástima! Puedes seguir el resto del cuadro.';

  @override
  String pushInvite(String name) {
    return '$name te invita a jugar';
  }

  @override
  String get nearbyWifi => 'Wi-Fi';

  @override
  String get nearbyBluetooth => 'Bluetooth';

  @override
  String get nearbyTechHint =>
      'Wi-Fi: todos los teléfonos en la misma red o punto de acceso. Bluetooth: sin red, Android con Android y iPhone con iPhone.';

  @override
  String get bluetoothPermission =>
      'Permite el Bluetooth y los dispositivos cercanos para jugar sin red.';

  @override
  String get bluetoothFailed =>
      'Bluetooth no disponible (apagado, permiso rechazado o sin servicios de Google). El Wi-Fi sigue activo.';

  @override
  String hostingOn(String tech) {
    return 'Sala visible en $tech';
  }

  @override
  String get navPlay => 'Jugar';

  @override
  String get navCommunity => 'Comunidad';

  @override
  String get navTournaments => 'Torneos';

  @override
  String get navChallenges => 'Retos';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabTrophies => 'Trofeos';

  @override
  String get tabHistory => 'Historial';

  @override
  String get tabMissions => 'Misiones';

  @override
  String get tabDaily => 'Reto diario';

  @override
  String get tabRankings => 'Rankings';

  @override
  String get tabFriends => 'Amigos';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSound => 'Sonidos y vibración';

  @override
  String get settingsServer => 'Servidor en línea';

  @override
  String get settingsAbout => 'Puntuación y acerca de';

  @override
  String get playModes => 'Modos de juego';

  @override
  String get onlineHubTitle => 'Jugar en línea';

  @override
  String get onlineHubStrangers => 'Contra desconocidos';

  @override
  String get onlineHubStrangersDesc => 'Te buscamos una partida ya';

  @override
  String get onlineHubPrivate => 'Sala privada';

  @override
  String get onlineHubPrivateDesc => 'Crea tu partida e invita a amigos';

  @override
  String get onlineHubJoin => 'Unirse con un código';

  @override
  String get onlineHubJoinDesc => 'Tienes un código de 6 caracteres';

  @override
  String get onlineHubTeams => 'Por equipos';

  @override
  String get onlineHubTeamsDesc => '2 equipos, los puntos se suman';

  @override
  String get wizPrevious => 'Atrás';

  @override
  String get wizContinue => 'Continuar';

  @override
  String wizStepOf(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get wizRecap => 'Resumen';

  @override
  String get wizRecapIntro => 'Revisa antes de empezar.';

  @override
  String get wizCategoriesQ => '¿Qué categorías?';

  @override
  String get wizCategoriesHint => 'Elige un pack o crea el tuyo.';

  @override
  String get wizRulesQ => 'Las reglas';

  @override
  String get wizOpponentsQ => '¿Contra quién?';

  @override
  String get wizTypeQ => '¿Qué tipo de partida?';

  @override
  String get wizNameQ => '¿Cómo se llama tu torneo?';

  @override
  String get wizSizeQ => '¿Cuántos jugadores?';

  @override
  String get wizPseudoQ => '¿Cómo te llamas?';

  @override
  String get wizAvatarQ => 'Elige tu avatar';

  @override
  String get wizReadyQ => '¡Todo listo!';

  @override
  String get wizTimerQ => '¿Cuánto tiempo por ronda?';

  @override
  String get wizRoundsQ => '¿Cuántas rondas?';

  @override
  String get wizOpponentsHint => 'La IA juega a tu nivel.';

  @override
  String get presetClassic => 'Clásico';

  @override
  String get presetTravel => 'Viajes';

  @override
  String get presetPop => 'Cultura pop';

  @override
  String get presetSport => 'Deportes';

  @override
  String get presetExpress => 'Exprés';

  @override
  String get presetCustom => 'A medida';

  @override
  String get typeClassicDesc => 'Cada uno por su cuenta';

  @override
  String get typeTeamsDesc => '2 equipos, los puntos se suman';

  @override
  String get continueSetup => '¿Continuar donde lo dejaste?';

  @override
  String get loading => 'Cargando…';

  @override
  String get needOnline => 'Conéctate al servidor para usar esta sección.';

  @override
  String get connect => 'Conectar';

  @override
  String get noHistoryAction => 'Empezar una partida';

  @override
  String get noFriendsAction => 'Añadir un amigo';

  @override
  String get noTournamentsAction => 'Crear un torneo';

  @override
  String get noEntriesAction => 'Jugar en línea';

  @override
  String get tournamentLeaveConfirm => '¿Salir de este torneo?';

  @override
  String get profileSetup => 'Configurar mi perfil';

  @override
  String get wizModeTeams => 'Equipos';

  @override
  String get wizModeSolo => 'Individual';

  @override
  String get dailyAlreadyPlayed =>
      'Ya jugaste hoy. Repite para mejorar tu puntuación.';

  @override
  String get messages => 'Mensajes';

  @override
  String get friendsMenu => 'Amigos';

  @override
  String get newMessage => 'Nuevo mensaje';

  @override
  String get pickFriend => 'Elige un amigo';

  @override
  String get noConversations => 'Sin conversaciones';

  @override
  String get noConversationsHint =>
      'Busca a un jugador por su apodo para hablar.';

  @override
  String get noMessagesYet => '¡Saluda!';

  @override
  String get typeMessage => 'Escribe un mensaje…';

  @override
  String get voiceMessage => 'Mensaje de voz';

  @override
  String get recordingTitle => 'Grabando…';

  @override
  String get recordingHint =>
      'Toca el micro para enviar, la papelera para cancelar.';

  @override
  String get micPermission =>
      'Permite el micrófono para enviar mensajes de voz.';

  @override
  String get sendFailed => 'Mensaje no enviado. Inténtalo de nuevo.';

  @override
  String get voiceUnavailable =>
      'Los mensajes de voz no están disponibles aquí.';

  @override
  String get notFriendsChat => 'Solo tus amigos pueden escribirte.';

  @override
  String get addFriendsFirst => 'Añade amigos para hablar con ellos.';

  @override
  String get addFriendsAction => 'Añadir amigos';

  @override
  String get wizCountryQ => '¿De qué país eres?';

  @override
  String get wizCountryHint => 'Tu bandera aparece en los rankings por país.';

  @override
  String get searchCountry => 'Buscar un país';

  @override
  String get changeCountry => 'Cambiar de país';

  @override
  String get noCountryFound => 'Ningún país encontrado';

  @override
  String get yourCountry => 'Tu país';

  @override
  String get searchPlayer => 'Buscar un jugador';

  @override
  String get searchPlayerHint => 'Apodo del jugador (mín. 2 letras)';

  @override
  String get noPlayerFound => 'Ningún jugador encontrado';

  @override
  String get yourFriends => 'Tus amigos';

  @override
  String get writeTo => 'Escribir';

  @override
  String get findByNickname => 'Buscar por apodo';

  @override
  String get orFriendCode => 'O con un código de amigo';

  @override
  String get sendRequest => 'Añadir como amigo';

  @override
  String get requestSent => 'Solicitud enviada';

  @override
  String get noRequests => 'Sin solicitudes pendientes.';

  @override
  String get tabRequests => 'Solicitudes';

  @override
  String get tabAdd => 'Añadir';

  @override
  String get lbWeek => 'Semana';

  @override
  String get lbMonth => 'Mes';

  @override
  String get lbYear => 'Año';

  @override
  String get photoTitle => 'Mi foto';

  @override
  String get photoGallery => 'Galería';

  @override
  String get photoCamera => 'Cámara';

  @override
  String get photoFailed => 'Foto no enviada. Inténtalo de nuevo.';

  @override
  String get faceToFace => 'Cara a cara';

  @override
  String get faceToFaceEmpty =>
      'Juega en línea para ver tus duelos contra otros jugadores.';

  @override
  String headToHeadLine(int games, int wins, int losses) {
    return '$games partidas · $wins G · $losses P';
  }

  @override
  String get voiceJoin => 'Unirse al chat de voz';

  @override
  String get voiceMute => 'Silenciar micrófono';

  @override
  String get voiceUnmute => 'Activar micrófono';

  @override
  String get accountTitle => 'Crea tu cuenta';

  @override
  String get accountSubtitle =>
      'Juegas con una cuenta temporal. Crea una cuenta para desbloquear:';

  @override
  String get accountPerkMessages => 'Mensajes escritos y de voz';

  @override
  String get accountPerkVoice => 'Chat de voz en las partidas';

  @override
  String get accountPerkFriends => 'Amigos y búsqueda de jugadores';

  @override
  String get accountPerkPhoto => 'Tu foto de perfil';

  @override
  String get accountPerkSave => 'Tu progreso en todos tus dispositivos';

  @override
  String get signInGoogle => 'Continuar con Google';

  @override
  String get signInFacebook => 'Continuar con Facebook';

  @override
  String get signInApple => 'Continuar con Apple';

  @override
  String get signInDiscord => 'Continuar con Discord';

  @override
  String get signInEmail => 'Continuar con correo';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get passwordHint => 'Contraseña (mínimo 8 caracteres)';

  @override
  String get createAccountBtn => 'Crear mi cuenta';

  @override
  String get signInBtn => 'Iniciar sesión';

  @override
  String get haveAccount => 'Ya tengo una cuenta';

  @override
  String get signInCancelled => 'Inicio de sesión cancelado.';

  @override
  String get invalidCredentials => 'Correo o contraseña incorrectos.';

  @override
  String get tempAccountBanner => 'Cuenta temporal';

  @override
  String get tempAccountHint =>
      'Crea una cuenta para desbloquear mensajes, llamadas y amigos.';

  @override
  String get createAccountAction => 'Crear una cuenta';

  @override
  String get accountRequired => 'Cuenta necesaria';

  @override
  String get accountRequiredHint => 'Crea una cuenta para usar esta función.';

  @override
  String get contestVoting => 'Votación en curso';

  @override
  String get contestAccepted => 'Palabra aceptada por voto';

  @override
  String voteTally(int yes, int no) {
    return '$yes a favor · $no en contra';
  }

  @override
  String accountBonus(int xp) {
    return '¡Cuenta creada! +$xp XP de regalo';
  }

  @override
  String get welcomeTitle2 => 'Bienvenido a Petit Bac';

  @override
  String get welcomeSub =>
      'Crea una cuenta para guardar tu progreso y hablar con amigos, o juega ya.';

  @override
  String get playWithoutAccount => 'Jugar sin cuenta';

  @override
  String get settingsAccount => 'Cuenta';

  @override
  String get accountLinked => 'Vinculado';

  @override
  String get accountLink => 'Vincular';

  @override
  String get accountEmailNone => 'Sin correo';

  @override
  String get accountEmailAdd => 'Añadir';

  @override
  String get accountManage => 'Gestionar mi cuenta';

  @override
  String get saveProgressTitle => 'Guarda tu progreso';

  @override
  String saveProgressHint(int xp) {
    return 'Crea una cuenta: conserva tu progreso y habla con amigos. +$xp XP de regalo.';
  }

  @override
  String get accountSubtitleNew => 'Crea tu cuenta para desbloquear:';

  @override
  String get categoriesPickEach => 'Elegir una por una';

  @override
  String get tabDuels => 'Duelos';

  @override
  String get tabOnlineChallenges => 'Retos';
}
