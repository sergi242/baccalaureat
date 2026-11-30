import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../push/push_service.dart';
import '../ui/widgets/avatars.dart';
import '../state/profile_controller.dart';
import '../state/settings_controller.dart';
import 'api.dart';
import 'direct_messages.dart';
import 'models.dart';
import 'tournament_models.dart';
import 'realtime.dart';

/// Server used when none is set in the settings. Override at build time
/// with --dart-define=API_URL=https://...
const defaultServerUrl = String.fromEnvironment(
  'API_URL',
  // Android emulator alias of the computer running `php artisan serve`.
  defaultValue: 'http://10.0.2.2:8000',
);

enum OnlineStatus { idle, connecting, needsCountry, ready, error }

/// A tournament match is open: both players can join its room.
class MatchReady {
  MatchReady(this.tournament, this.roomCode, this.round);
  final String tournament;
  final String roomCode;
  final int round;
}

/// A WebRTC message from another player of the room (voice chat).
class VoiceSignal {
  VoiceSignal({
    required this.room,
    required this.from,
    required this.kind,
    required this.data,
  });

  final String room;
  final int from;

  /// hello | offer | answer | ice | bye
  final String kind;
  final Map<String, dynamic> data;
}

class Invitation {
  Invitation(this.from, this.code);
  final OnlineUser from;
  final String code;
}

/// App-wide online state: guest account, realtime socket, invitations.
class OnlineSession extends ChangeNotifier {
  OnlineSession(
    this._prefs,
    this.settings,
    this.profile, {
    String namespace = 'online',
    PushService? push,
  }) : push = push ?? NoopPushService(),
       _tokenKey = '$namespace.token',
       _countryKey = '$namespace.country' {
    AvatarPhotos.baseUrl = serverUrl;
  }

  final PushService push;
  final String _tokenKey;
  final String _countryKey;

  final SharedPreferences _prefs;
  final SettingsController settings;
  final ProfileController profile;

  OnlineStatus status = OnlineStatus.idle;
  String? error;
  Api? api;
  Me? me;
  RealtimeClient? realtime;
  final _invitations = StreamController<Invitation>.broadcast();
  final _friendEvents = StreamController<String>.broadcast();
  final _matchReady = StreamController<MatchReady>.broadcast();
  final _dms = StreamController<(DirectMessage, OnlineUser)>.broadcast();
  final _voice = StreamController<VoiceSignal>.broadcast();

  /// STUN / TURN servers for the voice chat (from the server).
  List<Map<String, dynamic>> iceServers = const [
    {
      'urls': ['stun:stun.l.google.com:19302'],
    },
  ];

  /// Messages not read yet (badge of the Messages button).
  int unreadMessages = 0;

  /// Friend whose chat is open: their messages are read at once.
  int? openChatWith;
  StreamSubscription<RealtimeEvent>? _eventsSub;
  Future<void>? _pending;

  Stream<Invitation> get invitations => _invitations.stream;
  Stream<String> get friendEvents => _friendEvents.stream;
  Stream<MatchReady> get matchReady => _matchReady.stream;
  Stream<(DirectMessage, OnlineUser)> get directMessages => _dms.stream;
  Stream<VoiceSignal> get voiceSignals => _voice.stream;
  String? get country => _prefs.getString(_countryKey);
  String get serverUrl {
    final url = settings.serverUrl.trim();
    return (url.isEmpty ? defaultServerUrl : url).replaceAll(
      RegExp(r'/+$'),
      '',
    );
  }

  bool get isReady => status == OnlineStatus.ready;

  /// Signs in (or creates the guest account) and opens the socket.
  /// Saves the player's country, and updates the account when connected.
  Future<void> setCountry(String code) async {
    await _prefs.setString(_countryKey, code);
    if (isReady) {
      try {
        await api!.patch('me', {'country': code});
        await refreshMe();
      } catch (_) {}
    }
    notifyListeners();
  }

  Future<void> connect({required String language, String? country}) {
    if (country != null) _prefs.setString(_countryKey, country);
    if (isReady) return Future.value();
    return _pending ??= _connect(language).whenComplete(() => _pending = null);
  }

  Future<void> _connect(String language) async {
    AvatarPhotos.baseUrl = serverUrl;
    status = OnlineStatus.connecting;
    error = null;
    notifyListeners();
    try {
      final api = this.api = Api(serverUrl)
        ..token = _prefs.getString(_tokenKey);
      Map<String, dynamic>? user;
      if (api.token != null) {
        try {
          user = (await api.get('me'))['user'] as Map<String, dynamic>;
        } on ApiException catch (e) {
          if (e.status != 401) rethrow;
          api.token = null;
        }
      }
      if (user == null) {
        if (country == null) {
          status = OnlineStatus.needsCountry;
          notifyListeners();
          return;
        }
        final res = await api.post('auth/guest', {
          'name': profile.pseudo,
          'avatar': _stockAvatar,
          'language': language,
          'country': country,
        });
        api.token = res['token'] as String;
        await _prefs.setString(_tokenKey, api.token!);
        user = res['user'] as Map<String, dynamic>;
      } else if (user['name'] != profile.pseudo ||
          (!_hasPhoto && user['avatar'] != profile.avatar) ||
          user['language'] != language) {
        user =
            (await api.patch('me', {
                  'name': profile.pseudo,
                  if (!_hasPhoto) 'avatar': profile.avatar,
                  'language': language,
                }))['user']
                as Map<String, dynamic>;
      }
      // The picture lives on the server: follow it (set, changed or removed).
      final served = user['avatar'] as String;
      if (served.startsWith('photo:') != _hasPhoto ||
          (_hasPhoto && served != profile.avatar)) {
        profile.setIdentity(
          pseudo: profile.pseudo,
          avatar: served.startsWith('photo:')
              ? served
              : (user['avatar_id'] as String? ?? served),
        );
      }
      me = Me.fromJson(user);
      await _openRealtime();
      status = OnlineStatus.ready;
      _startPush();
      refreshUnread();
    } catch (e) {
      status = OnlineStatus.error;
      error = e.toString();
    }
    notifyListeners();
  }

  bool get _hasPhoto => profile.avatar.startsWith('photo:');

  /// Stock avatar to send when the profile uses a photo.
  String get _stockAvatar => _hasPhoto ? 'p01' : profile.avatar;

  /// Uploads a new profile picture; the profile then shows it.
  Future<void> uploadPhoto(Uint8List bytes, String filename) async {
    final res = await api!.postFile(
      'me/photo',
      field: 'photo',
      bytes: bytes,
      filename: filename,
    );
    final avatar = (res['user'] as Map<String, dynamic>)['avatar'] as String;
    profile.setIdentity(pseudo: profile.pseudo, avatar: avatar);
    await refreshMe();
  }

  /// Back to a stock avatar.
  Future<void> removePhoto(String stockAvatar) async {
    try {
      await api?.delete('me/photo');
    } catch (_) {}
    profile.setIdentity(pseudo: profile.pseudo, avatar: stockAvatar);
    if (isReady) await refreshMe();
  }

  bool _pushStarted = false;

  /// Registers the phone for push notifications once signed in. Does nothing
  /// when Firebase is not configured.
  void _startPush() {
    if (_pushStarted) return;
    _pushStarted = true;
    push.start((token) async {
      try {
        await api?.patch('me', {'fcm_token': token});
      } catch (_) {}
    });
  }

  Future<void> _openRealtime() async {
    final full = await api!.get('config') as Map<String, dynamic>;
    final config = full['reverb'] as Map<String, dynamic>;
    iceServers = ((full['ice'] as List?) ?? const [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final server = Uri.parse(serverUrl);
    // "localhost" in the server config means "same machine as the API".
    final host =
        const {'localhost', '127.0.0.1', '0.0.0.0'}.contains(config['host'])
        ? server.host
        : config['host'] as String;
    realtime?.close();
    final client = realtime = RealtimeClient(
      url: RealtimeClient.buildUrl(
        scheme: config['scheme'] as String,
        host: host,
        port: config['port'] as int,
        key: config['key'] as String,
      ),
      authorize: api!.authorizeChannel,
    )..open();
    client.subscribe('private-user.${me!.id}');
    _eventsSub?.cancel();
    _eventsSub = client.events.listen((e) {
      if (e.channel != 'private-user.${me?.id}') return;
      if (e.name == 'invitation') {
        _invitations.add(
          Invitation(
            OnlineUser.fromJson(e.data['from'] as Map<String, dynamic>),
            e.data['code'] as String,
          ),
        );
      } else if (e.name == 'match.ready') {
        _matchReady.add(
          MatchReady(
            e.data['tournament'] as String,
            e.data['code'] as String,
            e.data['round'] as int,
          ),
        );
      } else if (e.name == 'voice.signal') {
        _voice.add(
          VoiceSignal(
            room: e.data['room'] as String,
            from: e.data['from'] as int,
            kind: e.data['kind'] as String,
            data: Map<String, dynamic>.from((e.data['data'] as Map?) ?? {}),
          ),
        );
      } else if (e.name == 'dm.new') {
        final m = DirectMessage.fromJson(
          e.data['message'] as Map<String, dynamic>,
        );
        final from = OnlineUser.fromJson(
          e.data['from'] as Map<String, dynamic>,
        );
        if (openChatWith != from.id) {
          unreadMessages++;
          notifyListeners();
        }
        _dms.add((m, from));
      } else {
        _friendEvents.add(e.name);
      }
    });
  }

  /// Forgets the connection (server changed). The account token is kept
  /// only for the same server.
  void reset({bool forgetAccount = false}) {
    realtime?.close();
    realtime = null;
    _eventsSub?.cancel();
    if (forgetAccount) _prefs.remove(_tokenKey);
    status = OnlineStatus.idle;
    me = null;
    notifyListeners();
  }

  // ------------------------------------------------------------ account

  /// A real account (email or social login), not just a nickname.
  bool get hasAccount => me?.hasAccount ?? false;

  /// Works before any guest account exists (new phone, onboarding).
  Api get _authApi => api ?? Api(serverUrl);

  /// Social sign-in methods the server has switched on.
  Future<List<String>> socialProviders() async =>
      ((await _authApi.get('auth/providers'))['providers'] as List)
          .cast<String>();

  /// Name given by the provider or the server to an account created during
  /// onboarding: the player can keep it or change it.
  String? pendingName;

  /// Sign in (or sign up) with Google, Facebook, Apple or Discord in the
  /// browser. Signed in as a guest, the login is attached to this account;
  /// otherwise it finds (or creates) the player's account. During
  /// [onboarding] a brand new account keeps the profile being filled in.
  /// Returns true when the account was just created.
  Future<bool> socialLogin(
    String provider, {
    required String language,
    bool onboarding = false,
  }) async {
    final a = _authApi;
    final start = await a.post('auth/social/$provider/start');
    final result = await FlutterWebAuth2.authenticate(
      url: start['url'] as String,
      callbackUrlScheme: 'petitbac',
    );
    final uri = Uri.parse(result);
    final code = uri.queryParameters['code'];
    if (code == null) {
      throw ApiException(400, uri.queryParameters['error'] ?? 'failed');
    }
    return _adopt(
      await a.post('auth/social/exchange', {'code': code})
          as Map<String, dynamic>,
      language,
      onboarding: onboarding,
    );
  }

  /// Adds an e-mail and a password to the current account.
  Future<void> emailRegister(String email, String password) async {
    await api!.post('auth/register', {'email': email, 'password': password});
    await refreshMe();
  }

  /// Creates an account with e-mail and password and signs in (no guest
  /// account needed first). Returns true (the account is new).
  Future<bool> emailSignup(
    String email,
    String password, {
    required String language,
    bool onboarding = false,
  }) async => _adopt(
    await _authApi.post('auth/signup', {
      'email': email,
      'password': password,
      'language': language,
    }) as Map<String, dynamic>,
    language,
    onboarding: onboarding,
  );

  /// Signs in to an existing account with e-mail and password.
  Future<bool> emailLogin(
    String email,
    String password, {
    required String language,
  }) async => _adopt(
    await _authApi.post('auth/login', {'email': email, 'password': password})
        as Map<String, dynamic>,
    language,
  );

  /// Switches to the account the server answered with (token + profile).
  /// Returns whether it was just created.
  Future<bool> _adopt(
    Map<String, dynamic> res,
    String language, {
    bool onboarding = false,
  }) async {
    final user = res['user'] as Map<String, dynamic>;
    final created = res['created'] == true;
    await _prefs.setString(_tokenKey, res['token'] as String);
    final country = user['country'] as String?;
    if (country != null) await _prefs.setString(_countryKey, country);
    realtime?.close();
    realtime = null;
    _eventsSub?.cancel();
    _pushStarted = false;
    status = OnlineStatus.idle;
    api = null;
    _pending = null;
    if (onboarding && created) {
      // A new account while the profile is still being filled in: the
      // onboarding finishes the profile, the connection comes later.
      pendingName = user['name'] as String?;
      me = Me.fromJson(user);
      notifyListeners();
      return true;
    }
    // The server's profile wins: it is the player's account.
    profile.setIdentity(
      pseudo: user['name'] as String,
      avatar: user['avatar'] as String,
    );
    me = null;
    await connect(language: language);
    if (status == OnlineStatus.error) throw ApiException(0, 'network');
    return created;
  }

  Future<void> refreshMe() async {
    me = Me.fromJson((await api!.get('me'))['user'] as Map<String, dynamic>);
    notifyListeners();
  }

  // ------------------------------------------------------------- rooms

  Future<RoomBundle> createRoom(Map<String, dynamic> settings) async =>
      RoomBundle.fromJson(await api!.post('rooms', settings));

  Future<RoomBundle> joinRoom(String code) async => RoomBundle.fromJson(
    await api!.post('rooms/${code.trim().toUpperCase()}/join'),
  );

  Future<RoomBundle> matchmake(String language) async => RoomBundle.fromJson(
    await api!.post('matchmaking', {'language': language}),
  );

  // ------------------------------------------------------------ tournaments

  Future<TournamentState> createTournament(Map<String, dynamic> body) async =>
      TournamentState.fromJson(
        (await api!.post('tournaments', body))['tournament']
            as Map<String, dynamic>,
      );

  Future<TournamentState> tournament(String code) async =>
      TournamentState.fromJson(
        (await api!.get(
              'tournaments/${code.trim().toUpperCase()}',
            ))['tournament']
            as Map<String, dynamic>,
      );

  Future<TournamentState> joinTournament(String code) async =>
      TournamentState.fromJson(
        (await api!.post(
              'tournaments/${code.trim().toUpperCase()}/join',
            ))['tournament']
            as Map<String, dynamic>,
      );

  Future<TournamentState> startTournament(String code) async =>
      TournamentState.fromJson(
        (await api!.post('tournaments/$code/start'))['tournament']
            as Map<String, dynamic>,
      );

  Future<void> leaveTournament(String code) =>
      api!.post('tournaments/$code/leave');

  Future<List<TournamentSummary>> myTournaments() async =>
      ((await api!.get('tournaments'))['tournaments'] as List)
          .map((e) => TournamentSummary.fromJson(e as Map<String, dynamic>))
          .toList();

  // ----------------------------------------------------------- social

  Future<Map<String, dynamic>> friends() async =>
      await api!.get('friends') as Map<String, dynamic>;

  Future<void> addFriend(String code) =>
      api!.post('friends', {'friend_code': code.trim().toUpperCase()});

  /// Friend request to a player found by nickname.
  Future<void> addFriendById(int id) => api!.post('friends', {'user_id': id});

  Future<List<OnlineUser>> searchUsers(String query) async =>
      ((await api!.get('users/search', {'q': query.trim()}))['users'] as List)
          .map((e) => OnlineUser.fromJson(e as Map<String, dynamic>))
          .toList();

  /// Head to head against every player met, most played first.
  Future<List<Rival>> rivals() async =>
      ((await api!.get('rivals'))['rivals'] as List)
          .map((e) => Rival.fromJson(e as Map<String, dynamic>))
          .toList();

  Future<void> acceptFriend(int id) => api!.post('friends/$id/accept');

  Future<void> removeFriend(int id) => api!.delete('friends/$id');

  // ----------------------------------------------------------- messages

  Future<List<Conversation>> conversations() async {
    final j = await api!.get('messages') as Map<String, dynamic>;
    unreadMessages = j['unread'] as int? ?? 0;
    notifyListeners();
    return (j['conversations'] as List)
        .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> refreshUnread() async {
    try {
      await conversations();
    } catch (_) {}
  }

  /// Last messages with [userId], oldest first. Marks theirs as read.
  Future<List<DirectMessage>> thread(int userId, {int? before}) async {
    final j = await api!.get('messages/$userId', {
      if (before != null) 'before': '$before',
    }) as Map<String, dynamic>;
    refreshUnread();
    return (j['messages'] as List)
        .map((e) => DirectMessage.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<DirectMessage> sendText(int userId, String body) async =>
      DirectMessage.fromJson(
        (await api!.post('messages/$userId', {'body': body}))['message']
            as Map<String, dynamic>,
      );

  Future<DirectMessage> sendVoice(
    int userId,
    Uint8List bytes,
    int seconds,
  ) async => DirectMessage.fromJson(
    (await api!.postFile(
          'messages/$userId',
          field: 'audio',
          bytes: bytes,
          filename: 'voice.m4a',
          fields: {'seconds': '$seconds'},
        ))['message']
        as Map<String, dynamic>,
  );

  Future<Uint8List> voiceBytes(int messageId) =>
      api!.getBytes('messages/audio/$messageId');

  Future<void> invite(String roomCode, int userId) =>
      api!.post('rooms/$roomCode/invite', {'user_id': userId});

  Future<Map<String, dynamic>> leaderboard(String scope, String period) async =>
      await api!.get('leaderboard', {'scope': scope, 'period': period})
          as Map<String, dynamic>;

  @override
  void dispose() {
    realtime?.close();
    _invitations.close();
    _friendEvents.close();
    _matchReady.close();
    _dms.close();
    _voice.close();
    super.dispose();
  }
}
