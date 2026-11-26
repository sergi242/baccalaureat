// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Petit Bac';

  @override
  String get tagline => 'O jogo do stop';

  @override
  String get welcomeTitle => 'Bem-vindo!';

  @override
  String get choosePseudo => 'Escolha seu apelido';

  @override
  String get pseudoHint => 'Apelido';

  @override
  String get chooseAvatar => 'Escolha seu avatar';

  @override
  String get letsGo => 'Vamos lá!';

  @override
  String get navHome => 'Início';

  @override
  String get navRanking => 'Ranking';

  @override
  String get navProfile => 'Perfil';

  @override
  String get navSettings => 'Ajustes';

  @override
  String hello(String name) {
    return 'Olá $name 👋';
  }

  @override
  String levelShort(int level) {
    return 'Nív. $level';
  }

  @override
  String xpProgress(int xp, int next) {
    return '$xp / $next XP';
  }

  @override
  String get quickPlay => 'Jogar';

  @override
  String get quickPlaySub => 'Partida rápida contra 3 jogadores IA';

  @override
  String get gameModes => 'Modos de jogo';

  @override
  String get onlineSection => 'Online';

  @override
  String get modeClassic => 'Clássico';

  @override
  String get modeClassicDesc => 'Você contra 1 a 5 jogadores IA';

  @override
  String get modeDuel => 'Duelo';

  @override
  String get modeDuelDesc => 'Um contra um, vence o melhor';

  @override
  String get modeRoyale => 'Battle Royale';

  @override
  String get modeRoyaleDesc => 'O último de cada rodada é eliminado';

  @override
  String get modeSurvival => 'Sobrevivência';

  @override
  String get modeSurvivalDesc => 'Sem erros, o tempo diminui';

  @override
  String get modeDaily => 'Desafio do dia';

  @override
  String get modeDailyDesc => 'Mesma letra e categorias para todos';

  @override
  String dailyDone(int score) {
    return 'Feito hoje: $score pts';
  }

  @override
  String get createRoom => 'Criar partida privada';

  @override
  String get joinRoom => 'Entrar com um código';

  @override
  String get playStrangers => 'Jogar contra desconhecidos';

  @override
  String get teamMode => 'Equipes';

  @override
  String get tournament => 'Torneio';

  @override
  String get comingSoon => 'Em breve';

  @override
  String get onlineSoonTitle => 'Multijogador online';

  @override
  String get onlineSoonBody =>
      'As partidas online com amigos chegam em breve. Enquanto isso, treine contra a IA!';

  @override
  String get ok => 'OK';

  @override
  String get setupTitle => 'Preparar partida';

  @override
  String get categories => 'Categorias';

  @override
  String categoriesCount(int count) {
    return '$count selecionadas';
  }

  @override
  String get addCategory => 'Criar categoria';

  @override
  String get customCategoryHint => 'Ex.: Instrumento musical';

  @override
  String get customCategoryNote =>
      'Categorias personalizadas não estão no dicionário: conteste suas respostas para validá-las.';

  @override
  String get add => 'Adicionar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get timer => 'Cronômetro';

  @override
  String seconds(int count) {
    return '$count s';
  }

  @override
  String get roundsLabel => 'Rodadas';

  @override
  String get opponents => 'Adversários IA';

  @override
  String get difficulty => 'Dificuldade';

  @override
  String get diffEasy => 'Fácil';

  @override
  String get diffMedium => 'Médio';

  @override
  String get diffHard => 'Difícil';

  @override
  String get hardLetters => 'Excluir K, Q, W, X, Y, Z';

  @override
  String get startGame => 'Começar partida';

  @override
  String get minCategories => 'Escolha pelo menos 3 categorias';

  @override
  String roundOf(int current, int total) {
    return 'Rodada $current/$total';
  }

  @override
  String roundN(int current) {
    return 'Rodada $current';
  }

  @override
  String get drawingLetter => 'Sorteando a letra…';

  @override
  String get theLetterIs => 'A letra é';

  @override
  String get stop => 'STOP';

  @override
  String get fillAll => 'Preencha todas as casas para dizer STOP';

  @override
  String saidStop(String name) {
    return '$name disse STOP!';
  }

  @override
  String get youSaidStop => 'Você disse STOP!';

  @override
  String get timeUp => 'Tempo esgotado!';

  @override
  String botFinished(String name) {
    return '$name terminou';
  }

  @override
  String get roundResults => 'Resultados da rodada';

  @override
  String get statusUnique => 'Única';

  @override
  String get statusShared => 'Repetida';

  @override
  String get statusEmpty => 'Vazia';

  @override
  String get statusWrongLetter => 'Letra errada';

  @override
  String get statusUnknown => 'Desconhecida';

  @override
  String get contest => 'Contestar';

  @override
  String get contested => 'Validada após contestação';

  @override
  String correctedTo(String word) {
    return 'Corrigido: $word';
  }

  @override
  String get roundRanking => 'Rodada';

  @override
  String get overall => 'Total';

  @override
  String points(int count) {
    return '$count pts';
  }

  @override
  String get nextRound => 'Próxima rodada';

  @override
  String get seeResults => 'Ver resultados';

  @override
  String willBeEliminated(String name) {
    return '$name será eliminado';
  }

  @override
  String get youWillBeEliminated => 'Você é o último: eliminado!';

  @override
  String get survivalFailed => 'Um erro… a sobrevivência acaba aqui.';

  @override
  String get survivalOk => 'Sem erros! Próxima rodada, menos tempo.';

  @override
  String get gameOver => 'Fim de jogo';

  @override
  String get victory => 'Vitória!';

  @override
  String rankLabel(int rank, int total) {
    return 'Lugar $rank de $total';
  }

  @override
  String survivedRounds(int count) {
    return '$count rodadas sobrevividas';
  }

  @override
  String xpGained(int count) {
    return '+$count XP';
  }

  @override
  String get newTrophies => 'Novos troféus';

  @override
  String get playAgain => 'Jogar de novo';

  @override
  String get backHome => 'Início';

  @override
  String get quitTitle => 'Sair da partida?';

  @override
  String get quitBody => 'Seu progresso será perdido.';

  @override
  String get quit => 'Sair';

  @override
  String get othersAnswers => 'Respostas dos outros';

  @override
  String get stats => 'Estatísticas';

  @override
  String get statGames => 'Partidas';

  @override
  String get statWins => 'Vitórias';

  @override
  String get statWinRate => '% vitórias';

  @override
  String get statPoints => 'Pontos totais';

  @override
  String get statBest => 'Melhor pontuação';

  @override
  String get statWords => 'Palavras válidas';

  @override
  String get statUnique => 'Palavras únicas';

  @override
  String get statSurvival => 'Recorde sobrevivência';

  @override
  String get history => 'Histórico';

  @override
  String get noHistory => 'Nenhuma partida ainda. Bora jogar!';

  @override
  String get trophiesTitle => 'Troféus';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get save => 'Salvar';

  @override
  String get personalRecords => 'Recordes pessoais';

  @override
  String get globalSoon =>
      'Rankings mundial, por país e temporadas: em breve online';

  @override
  String get language => 'Idioma';

  @override
  String get languageNote => 'O idioma também escolhe o dicionário do jogo.';

  @override
  String get systemLanguage => 'Idioma do telefone';

  @override
  String get sound => 'Sons';

  @override
  String get vibrations => 'Vibração';

  @override
  String get scoringRules => 'Pontuação';

  @override
  String get ruleUnique => 'Resposta correta e única';

  @override
  String get ruleShared => 'Mesma resposta de outro jogador';

  @override
  String get ruleInvalid => 'Resposta errada ou vazia';

  @override
  String get ruleContest => 'Resposta contestada e validada';

  @override
  String get about => 'Sobre';

  @override
  String get aboutBody =>
      'Dicionário integrado com correção de erros de digitação. Versão 1.0';

  @override
  String get resetProgress => 'Redefinir';

  @override
  String get trophyFirstGame => 'Primeira partida';

  @override
  String get trophyFirstWin => 'Primeira vitória';

  @override
  String get trophyTenWins => '10 vitórias';

  @override
  String get trophyHundredWords => '100 palavras válidas';

  @override
  String get trophyPerfectRound => 'Rodada perfeita';

  @override
  String get trophySpeedy => 'Rápido como um raio';

  @override
  String get trophySurvivor5 => 'Sobrevivente: 5 rodadas';

  @override
  String get trophySurvivor10 => 'Sobrevivente: 10 rodadas';

  @override
  String get trophyRoyaleWin => 'Campeão Battle Royale';

  @override
  String get trophyLevel5 => 'Nível 5';

  @override
  String get trophyDailyPlayer => 'Desafio do dia feito';

  @override
  String get dailyAlreadyPlayed =>
      'Já jogou hoje. Jogue de novo para melhorar.';
}
