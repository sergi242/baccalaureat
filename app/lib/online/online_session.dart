import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../state/profile_controller.dart';
import '../state/settings_controller.dart';
import 'api.dart';
import 'models.dart';
import 'realtime.dart';

/// Server used when none is set in the settings. Override at build time
/// with --dart-define=API_URL=https://...
const defaultServerUrl = String.fromEnvironment(
  'API_URL',
  // Android emulator alias of the computer running `php artisan serve`.
  defaultValue: 'http://10.0.2.2:8000',
);

enum OnlineStatus { idle, connecting, needsCountry, ready, error }

class Invitation {
  Invitation(this.from, this.code);
  final OnlineUser from;
  final String code;
}

class RoomBundle {
  RoomBundle(this.room, this.messages);
  final RoomState room;
  final List<ChatMessage> messages;

  factory RoomBundle.fromJson(dynamic j) => RoomBundle(
    RoomState.fromJson(j['room'] as Map<String, dynamic>),
    ((j['messages'] as List?) ?? [])
        .map((m) => ChatMessage.fromJson(m as Map<String, dynamic>))
        .toList(),
  );
}

/// App-wide online state: guest account, realtime socket, invitations.
class OnlineSession extends ChangeNotifier {
  OnlineSession(
    this._prefs,
    this.settings,
    this.profile, {
    String namespace = 'online',
  }) : _tokenKey = '$namespace.token',
       _countryKey = '$namespace.country';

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
  StreamSubscription<RealtimeEvent>? _eventsSub;
  Future<void>? _pending;

  Stream<Invitation> get invitations => _invitations.stream;
  Stream<String> get friendEvents => _friendEvents.stream;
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
  Future<void> connect({required String language, String? country}) {
    if (country != null) _prefs.setString(_countryKey, country);
    if (isReady) return Future.value();
    return _pending ??= _connect(language).whenComplete(() => _pending = null);
  }

  Future<void> _connect(String language) async {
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
          'avatar': profile.avatar,
          'language': language,
          'country': country,
        });
        api.token = res['token'] as String;
        await _prefs.setString(_tokenKey, api.token!);
        user = res['user'] as Map<String, dynamic>;
      } else if (user['name'] != profile.pseudo ||
          user['avatar'] != profile.avatar ||
          user['language'] != language) {
        user =
            (await api.patch('me', {
                  'name': profile.pseudo,
                  'avatar': profile.avatar,
                  'language': language,
                }))['user']
                as Map<String, dynamic>;
      }
      me = Me.fromJson(user);
      await _openRealtime();
      status = OnlineStatus.ready;
    } catch (e) {
      status = OnlineStatus.error;
      error = e.toString();
    }
    notifyListeners();
  }

  Future<void> _openRealtime() async {
    final config = (await api!.get('config'))['reverb'] as Map<String, dynamic>;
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

  // ----------------------------------------------------------- social

  Future<Map<String, dynamic>> friends() async =>
      await api!.get('friends') as Map<String, dynamic>;

  Future<void> addFriend(String code) =>
      api!.post('friends', {'friend_code': code.trim().toUpperCase()});

  Future<void> acceptFriend(int id) => api!.post('friends/$id/accept');

  Future<void> removeFriend(int id) => api!.delete('friends/$id');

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
    super.dispose();
  }
}
