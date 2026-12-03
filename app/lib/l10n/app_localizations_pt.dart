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
    return 'Olá $name!';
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
  String get fullAlphabet => 'Partida completa (A → Z)';

  @override
  String get fullAlphabetDesc => '26 rodadas, cada letra do alfabeto uma vez';

  @override
  String get myCategories => 'Minhas categorias';

  @override
  String get myCategoriesNote =>
      'Elas entram na grade. Respostas validadas por contestação ficam guardadas e a IA passa a usá-las.';

  @override
  String get noCustomCategories => 'Nenhuma categoria personalizada ainda.';

  @override
  String learnedCount(int count) {
    return '$count palavras aprendidas';
  }

  @override
  String get delete => 'Excluir';

  @override
  String get onlineConnecting => 'Conectando ao servidor…';

  @override
  String get onlineError =>
      'Servidor inacessível. Verifique sua conexão ou o endereço do servidor em Ajustes.';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get chooseCountry => 'Seu país (para o ranking por país)';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get roomCodeHint => 'Código de 6 caracteres';

  @override
  String get join => 'Entrar';

  @override
  String get friends => 'Amigos';

  @override
  String get leaderboards => 'Rankings';

  @override
  String get teamsToggle => 'Equipes (2 contra 2 ou mais)';

  @override
  String get maxPlayers => 'Máx. de jogadores';

  @override
  String get create => 'Criar';

  @override
  String get roomCode => 'Código da partida';

  @override
  String get codeCopied => 'Código copiado!';

  @override
  String playersCount(int count, int max) {
    return '$count/$max jogadores';
  }

  @override
  String get host => 'Anfitrião';

  @override
  String get needTwoPlayers => 'São necessários pelo menos 2 jogadores';

  @override
  String get waitingHost => 'Aguardando o anfitrião…';

  @override
  String get publicAutostart =>
      'Procurando jogadores… a partida começa sozinha.';

  @override
  String get invite => 'Convidar';

  @override
  String inviteSent(String name) {
    return 'Convite enviado para $name';
  }

  @override
  String invitationFrom(String name) {
    return '$name convidou você para jogar';
  }

  @override
  String get chat => 'Chat';

  @override
  String get chatHint => 'Escreva uma mensagem…';

  @override
  String get noMessages => 'Nenhuma mensagem ainda.';

  @override
  String teamN(int current) {
    return 'Equipe $current';
  }

  @override
  String get waitingAnswers => 'Recolhendo respostas…';

  @override
  String get accept => 'Aceitar';

  @override
  String get reject => 'Recusar';

  @override
  String get contestOpen => 'Contestada: votem!';

  @override
  String get contestRejected => 'Palavra recusada por voto';

  @override
  String votes(int yes, int no) {
    return 'Sim $yes · Não $no';
  }

  @override
  String get lbGlobal => 'Mundo';

  @override
  String get lbCountry => 'Meu país';

  @override
  String get lbSeason => 'Temporada';

  @override
  String get lbAllTime => 'Desde sempre';

  @override
  String yourRank(int rank) {
    return 'Sua posição: $rank';
  }

  @override
  String get noEntries => 'Ninguém ainda. Jogue uma partida online!';

  @override
  String winsGames(int wins, int count) {
    return '$wins V · $count partidas';
  }

  @override
  String get myFriendCode => 'Meu código de amigo';

  @override
  String get addFriend => 'Adicionar amigo';

  @override
  String get friendCodeHint => 'Código do seu amigo';

  @override
  String get requests => 'Pedidos';

  @override
  String get pendingSent => 'Pendentes';

  @override
  String versus(int count, int wins, int losses) {
    return '$count partidas juntos · $wins V – $losses D';
  }

  @override
  String get noFriends => 'Adicione amigos com o código deles.';

  @override
  String get friendAdded => 'Pedido enviado!';

  @override
  String get serverUrl => 'Servidor online';

  @override
  String get errGameStarted => 'A partida já começou.';

  @override
  String get errRoomFull => 'Esta sala está cheia.';

  @override
  String get errNotFound => 'Código não encontrado.';

  @override
  String get errGeneric => 'Ops, algo deu errado. Tente de novo.';

  @override
  String playerJoined(String name) {
    return '$name entrou';
  }

  @override
  String playerLeft(String name) {
    return '$name saiu';
  }

  @override
  String get leaveRoom => 'Sair da sala';

  @override
  String teamWins(int current) {
    return 'A equipe $current venceu!';
  }

  @override
  String get onlineGame => 'Partida online';

  @override
  String get submittedWaiting => 'Respostas enviadas. Aguardando os outros…';

  @override
  String get modeOnline => 'Online';

  @override
  String get modeOnlineDesc => 'Partida contra jogadores reais';

  @override
  String get modeNearby => 'Por perto';

  @override
  String get modeNearbyDesc => 'Partida com as pessoas ao seu redor';

  @override
  String get duelRoom => 'Duel Room';

  @override
  String get duelRoomDesc => 'Jogue com quem está por perto, sem internet';

  @override
  String get nearbySearching => 'Procurando jogadores por perto…';

  @override
  String get nearbyHint =>
      'Fiquem no mesmo Wi-Fi ou conectem no roteador de um dos celulares. Não precisa de internet.';

  @override
  String get hostRoom => 'Criar uma sala aqui';

  @override
  String get joinByIp => 'Entrar pelo endereço';

  @override
  String get ipHint => 'Endereço (ex.: 192.168.1.20)';

  @override
  String yourAddress(String ip) {
    return 'Endereço desta sala: $ip';
  }

  @override
  String get nearbyUnsupported => 'O jogo por perto não está disponível aqui.';

  @override
  String get tapToJoin => 'Toque numa sala para entrar';

  @override
  String get you => 'Você';

  @override
  String get vs => 'Vs.';

  @override
  String get challenges => 'Desafios';

  @override
  String get dailyMissions => 'Missões do dia';

  @override
  String missionPlay(int count) {
    return 'Jogue $count partidas';
  }

  @override
  String missionWin(int count) {
    return 'Vença $count partida';
  }

  @override
  String missionValid(int count) {
    return 'Ache $count palavras válidas';
  }

  @override
  String missionUnique(int count) {
    return 'Ache $count palavras únicas';
  }

  @override
  String get missionPerfect => 'Faça uma rodada perfeita';

  @override
  String missionStop(int count) {
    return 'Diga STOP primeiro $count vezes';
  }

  @override
  String get missionMulti => 'Jogue uma partida online ou por perto';

  @override
  String missionSurvival(int count) {
    return 'Sobreviva a $count rodadas na Sobrevivência';
  }

  @override
  String get missionFull => 'Termine uma partida completa A → Z';

  @override
  String get claim => 'Resgatar';

  @override
  String get claimed => 'Resgatado';

  @override
  String get onlineDaily => 'Desafio diário ranqueado';

  @override
  String get onlineDailyDesc =>
      'Mesma letra para o mundo todo. Uma tentativa, ranking por país.';

  @override
  String dailyPlayers(int count) {
    return '$count jogadores hoje';
  }

  @override
  String get playNow => 'Jogar agora';

  @override
  String yourScore(int score) {
    return 'Sua pontuação: $score pts';
  }

  @override
  String get dailyRules =>
      '10 pts por resposta certa + 1 pt por segundo restante';

  @override
  String get lbCountries => 'Países';

  @override
  String get lbToday => 'Desafio do dia';

  @override
  String playersN(int count) {
    return '$count jogadores';
  }

  @override
  String get seeRanking => 'Ver o ranking';

  @override
  String get send => 'Enviar';

  @override
  String get localGame => 'Partida local';

  @override
  String get soloDaily => 'Desafio diário solo';

  @override
  String get bracket => 'Chave';

  @override
  String get tournaments => 'Torneios';

  @override
  String get createTournament => 'Criar um torneio';

  @override
  String get joinTournament => 'Entrar com um código';

  @override
  String get tournamentName => 'Nome do torneio';

  @override
  String get tournamentRules =>
      'Eliminatória 1 contra 1. Cada partida tem 3 rodadas. Empate: rodada decisiva e depois o melhor cabeça de chave.';

  @override
  String get tournamentCode => 'Código do torneio';

  @override
  String get tournamentStart => 'Começar o torneio';

  @override
  String get needThreePlayers => 'São necessários pelo menos 3 jogadores';

  @override
  String get errTournamentStarted => 'Este torneio já começou.';

  @override
  String get errTournamentFull => 'Este torneio está cheio.';

  @override
  String get tournamentRegistering => 'Inscrições abertas';

  @override
  String get tournamentRunning => 'Em andamento';

  @override
  String get tournamentFinished => 'Encerrado';

  @override
  String get noTournaments => 'Nenhum torneio ainda. Crie um!';

  @override
  String get roundFinal => 'Final';

  @override
  String get roundSemi => 'Semifinais';

  @override
  String get roundQuarter => 'Quartas de final';

  @override
  String roundNumber(int current) {
    return 'Fase $current';
  }

  @override
  String get matchReady => 'Sua partida está pronta!';

  @override
  String get playMatch => 'Jogar a partida';

  @override
  String matchDeadline(int count) {
    return 'Entre em $count s ou perde';
  }

  @override
  String get matchWaiting => 'Aguardando seu adversário…';

  @override
  String get matchPending => 'Em breve';

  @override
  String youAreEliminated(int current) {
    return 'Eliminado na fase $current';
  }

  @override
  String get youAreChampion => 'Você é o campeão!';

  @override
  String championName(String name) {
    return 'Campeão: $name';
  }

  @override
  String get resultBye => 'Classificado direto';

  @override
  String get resultForfeit => 'Desistência';

  @override
  String get resultWalkover => 'Ausência';

  @override
  String get resultTiebreak => 'Desempate';

  @override
  String seedN(int current) {
    return 'Cabeça de chave $current';
  }

  @override
  String get backToBracket => 'Voltar à chave';

  @override
  String nextRoundAuto(int count) {
    return 'Próxima rodada em $count s';
  }

  @override
  String get suddenDeath => 'Rodada decisiva';

  @override
  String get tournamentMatch => 'Partida de torneio';

  @override
  String get leaveTournament => 'Sair do torneio';

  @override
  String get tournamentMatchLoser =>
      'Que pena! Você pode acompanhar o resto da chave.';

  @override
  String pushInvite(String name) {
    return '$name convidou você para jogar';
  }

  @override
  String get nearbyWifi => 'Wi-Fi';

  @override
  String get nearbyBluetooth => 'Bluetooth';

  @override
  String get nearbyTechHint =>
      'Wi-Fi: todos os celulares na mesma rede ou roteador. Bluetooth: sem rede, Android com Android e iPhone com iPhone.';

  @override
  String get bluetoothPermission =>
      'Permita o Bluetooth e dispositivos próximos para jogar sem rede.';

  @override
  String get bluetoothFailed =>
      'Bluetooth indisponível (desligado, permissão negada ou sem serviços do Google). O Wi-Fi continua ativo.';

  @override
  String hostingOn(String tech) {
    return 'Sala visível em $tech';
  }

  @override
  String get navPlay => 'Jogar';

  @override
  String get navCommunity => 'Comunidade';

  @override
  String get navTournaments => 'Torneios';

  @override
  String get navChallenges => 'Desafios';

  @override
  String get tabStats => 'Stats';

  @override
  String get tabTrophies => 'Troféus';

  @override
  String get tabHistory => 'Histórico';

  @override
  String get tabMissions => 'Missões';

  @override
  String get tabDaily => 'Desafio diário';

  @override
  String get tabRankings => 'Rankings';

  @override
  String get tabFriends => 'Amigos';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSound => 'Sons e vibração';

  @override
  String get settingsServer => 'Servidor online';

  @override
  String get settingsAbout => 'Pontuação e sobre';

  @override
  String get playModes => 'Modos de jogo';

  @override
  String get onlineHubTitle => 'Jogar online';

  @override
  String get onlineHubStrangers => 'Contra desconhecidos';

  @override
  String get onlineHubStrangersDesc => 'Achamos uma partida já';

  @override
  String get onlineHubPrivate => 'Sala privada';

  @override
  String get onlineHubPrivateDesc => 'Crie sua partida e convide amigos';

  @override
  String get onlineHubJoin => 'Entrar com um código';

  @override
  String get onlineHubJoinDesc => 'Você recebeu um código de 6 caracteres';

  @override
  String get onlineHubTeams => 'Em equipes';

  @override
  String get onlineHubTeamsDesc => '2 equipes, os pontos se somam';

  @override
  String get wizPrevious => 'Voltar';

  @override
  String get wizContinue => 'Continuar';

  @override
  String wizStepOf(int current, int total) {
    return 'Etapa $current de $total';
  }

  @override
  String get wizRecap => 'Resumo';

  @override
  String get wizRecapIntro => 'Confira antes de começar.';

  @override
  String get wizCategoriesQ => 'Quais categorias?';

  @override
  String get wizCategoriesHint => 'Escolha um pack ou monte o seu.';

  @override
  String get wizRulesQ => 'As regras';

  @override
  String get wizOpponentsQ => 'Contra quem?';

  @override
  String get wizTypeQ => 'Que tipo de partida?';

  @override
  String get wizNameQ => 'Como se chama seu torneio?';

  @override
  String get wizSizeQ => 'Quantos jogadores?';

  @override
  String get wizPseudoQ => 'Qual é o seu nome?';

  @override
  String get wizAvatarQ => 'Escolha seu avatar';

  @override
  String get wizReadyQ => 'Tudo pronto!';

  @override
  String get wizTimerQ => 'Quanto tempo por rodada?';

  @override
  String get wizRoundsQ => 'Quantas rodadas?';

  @override
  String get wizOpponentsHint => 'A IA joga no seu nível.';

  @override
  String get presetClassic => 'Clássico';

  @override
  String get presetTravel => 'Viagem';

  @override
  String get presetPop => 'Cultura pop';

  @override
  String get presetSport => 'Esportes';

  @override
  String get presetExpress => 'Expresso';

  @override
  String get presetCustom => 'Personalizado';

  @override
  String get typeClassicDesc => 'Cada um por si';

  @override
  String get typeTeamsDesc => '2 equipes, os pontos se somam';

  @override
  String get continueSetup => 'Continuar de onde parou?';

  @override
  String get loading => 'Carregando…';

  @override
  String get needOnline => 'Conecte-se ao servidor para usar esta seção.';

  @override
  String get connect => 'Conectar';

  @override
  String get noHistoryAction => 'Começar uma partida';

  @override
  String get noFriendsAction => 'Adicionar um amigo';

  @override
  String get noTournamentsAction => 'Criar um torneio';

  @override
  String get noEntriesAction => 'Jogar online';

  @override
  String get tournamentLeaveConfirm => 'Sair deste torneio?';

  @override
  String get profileSetup => 'Configurar meu perfil';

  @override
  String get wizModeTeams => 'Equipes';

  @override
  String get wizModeSolo => 'Individual';

  @override
  String get dailyAlreadyPlayed =>
      'Já jogou hoje. Jogue de novo para melhorar.';

  @override
  String get messages => 'Mensagens';

  @override
  String get friendsMenu => 'Amigos';

  @override
  String get newMessage => 'Nova mensagem';

  @override
  String get pickFriend => 'Escolha um amigo';

  @override
  String get noConversations => 'Nenhuma conversa';

  @override
  String get noConversationsHint =>
      'Busque um jogador pelo apelido para conversar.';

  @override
  String get noMessagesYet => 'Diga olá!';

  @override
  String get typeMessage => 'Digite uma mensagem…';

  @override
  String get voiceMessage => 'Mensagem de voz';

  @override
  String get recordingTitle => 'Gravando…';

  @override
  String get recordingHint =>
      'Toque no microfone para enviar, na lixeira para cancelar.';

  @override
  String get micPermission =>
      'Permita o microfone para enviar mensagens de voz.';

  @override
  String get sendFailed => 'Mensagem não enviada. Tente de novo.';

  @override
  String get voiceUnavailable => 'Mensagens de voz não estão disponíveis aqui.';

  @override
  String get notFriendsChat => 'Só amigos podem escrever para você.';

  @override
  String get addFriendsFirst => 'Adicione amigos para conversar.';

  @override
  String get addFriendsAction => 'Adicionar amigos';

  @override
  String get wizCountryQ => 'De que país você é?';

  @override
  String get wizCountryHint => 'Sua bandeira aparece nos rankings por país.';

  @override
  String get searchCountry => 'Buscar um país';

  @override
  String get changeCountry => 'Trocar de país';

  @override
  String get noCountryFound => 'Nenhum país encontrado';

  @override
  String get yourCountry => 'Seu país';

  @override
  String get searchPlayer => 'Buscar um jogador';

  @override
  String get searchPlayerHint => 'Apelido do jogador (mín. 2 letras)';

  @override
  String get noPlayerFound => 'Nenhum jogador encontrado';

  @override
  String get yourFriends => 'Seus amigos';

  @override
  String get writeTo => 'Escrever';

  @override
  String get findByNickname => 'Buscar por apelido';

  @override
  String get orFriendCode => 'Ou com um código de amigo';

  @override
  String get sendRequest => 'Adicionar como amigo';

  @override
  String get requestSent => 'Pedido enviado';

  @override
  String get noRequests => 'Nenhum pedido pendente.';

  @override
  String get tabRequests => 'Pedidos';

  @override
  String get tabAdd => 'Adicionar';

  @override
  String get lbWeek => 'Semana';

  @override
  String get lbMonth => 'Mês';

  @override
  String get lbYear => 'Ano';

  @override
  String get photoTitle => 'Minha foto';

  @override
  String get photoGallery => 'Galeria';

  @override
  String get photoCamera => 'Câmera';

  @override
  String get photoFailed => 'Foto não enviada. Tente de novo.';

  @override
  String get faceToFace => 'Frente a frente';

  @override
  String get faceToFaceEmpty =>
      'Jogue online para ver seus duelos contra outros jogadores.';

  @override
  String headToHeadLine(int games, int wins, int losses) {
    return '$games partidas · $wins V · $losses D';
  }

  @override
  String get voiceJoin => 'Entrar no chat de voz';

  @override
  String get voiceMute => 'Silenciar microfone';

  @override
  String get voiceUnmute => 'Ativar microfone';

  @override
  String get accountTitle => 'Crie sua conta';

  @override
  String get accountSubtitle =>
      'Você joga com uma conta temporária. Crie uma conta para liberar:';

  @override
  String get accountPerkMessages => 'Mensagens escritas e de voz';

  @override
  String get accountPerkVoice => 'Chat de voz nas partidas';

  @override
  String get accountPerkFriends => 'Amigos e busca de jogadores';

  @override
  String get accountPerkPhoto => 'Sua foto de perfil';

  @override
  String get accountPerkSave => 'Seu progresso em todos os dispositivos';

  @override
  String get signInGoogle => 'Continuar com Google';

  @override
  String get signInFacebook => 'Continuar com Facebook';

  @override
  String get signInApple => 'Continuar com Apple';

  @override
  String get signInDiscord => 'Continuar com Discord';

  @override
  String get signInEmail => 'Continuar com e-mail';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordHint => 'Senha (mínimo 8 caracteres)';

  @override
  String get createAccountBtn => 'Criar minha conta';

  @override
  String get signInBtn => 'Entrar';

  @override
  String get haveAccount => 'Já tenho uma conta';

  @override
  String get signInCancelled => 'Login cancelado.';

  @override
  String get invalidCredentials => 'E-mail ou senha incorretos.';

  @override
  String get tempAccountBanner => 'Conta temporária';

  @override
  String get tempAccountHint =>
      'Crie uma conta para liberar mensagens, chamadas e amigos.';

  @override
  String get createAccountAction => 'Criar uma conta';

  @override
  String get accountRequired => 'Conta necessária';

  @override
  String get accountRequiredHint => 'Crie uma conta para usar este recurso.';

  @override
  String get contestVoting => 'Votação em andamento';

  @override
  String get contestAccepted => 'Palavra aceita por voto';

  @override
  String voteTally(int yes, int no) {
    return '$yes a favor · $no contra';
  }

  @override
  String accountBonus(int xp) {
    return 'Conta criada! +$xp XP de presente';
  }

  @override
  String get welcomeTitle2 => 'Bem-vindo ao Petit Bac';

  @override
  String get welcomeSub =>
      'Crie uma conta para guardar seu progresso e conversar com amigos, ou jogue já.';

  @override
  String get playWithoutAccount => 'Jogar sem conta';

  @override
  String get settingsAccount => 'Conta';

  @override
  String get accountLinked => 'Vinculado';

  @override
  String get accountLink => 'Vincular';

  @override
  String get accountEmailNone => 'Sem e-mail';

  @override
  String get accountEmailAdd => 'Adicionar';

  @override
  String get accountManage => 'Gerenciar minha conta';

  @override
  String get saveProgressTitle => 'Salve seu progresso';

  @override
  String saveProgressHint(int xp) {
    return 'Crie uma conta: guarde seu progresso e converse com amigos. +$xp XP de presente.';
  }

  @override
  String get accountSubtitleNew => 'Crie sua conta para liberar:';

  @override
  String get categoriesPickEach => 'Escolher uma a uma';

  @override
  String get tabDuels => 'Duelos';

  @override
  String get tabOnlineChallenges => 'Desafios';
}
