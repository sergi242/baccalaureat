import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// A push notification, in-app or tapped.
class PushMessage {
  const PushMessage({
    required this.type,
    required this.title,
    required this.body,
    this.data = const {},
  });

  /// `invite` or `match_ready` (set by the backend).
  final String type;
  final String title;
  final String body;
  final Map<String, String> data;

  String? get code => data['code'];
}

/// Push notifications. The real implementation needs Firebase keys given at
/// build time; without them [NoopPushService] is used, so the app builds,
/// runs and is tested without any Firebase file.
abstract class PushService {
  /// Message received while the app is open (Android shows no system
  /// notification then: the app shows its own banner).
  Stream<PushMessage> get foreground;

  /// Notification tapped by the user (app was in the background or closed).
  Stream<PushMessage> get opened;

  /// Asks permission, then calls [register] with the device token (and again
  /// whenever it changes).
  Future<void> start(Future<void> Function(String? token) register);
}

class NoopPushService implements PushService {
  @override
  Stream<PushMessage> get foreground => const Stream.empty();
  @override
  Stream<PushMessage> get opened => const Stream.empty();
  @override
  Future<void> start(Future<void> Function(String? token) register) async {}
}

/// Firebase keys passed with --dart-define (see README, "Notifications push").
abstract final class FcmConfig {
  static const apiKey = String.fromEnvironment('FCM_API_KEY');
  static const appId = String.fromEnvironment('FCM_APP_ID');
  static const senderId = String.fromEnvironment('FCM_SENDER_ID');
  static const projectId = String.fromEnvironment('FCM_PROJECT_ID');

  static bool get isSet =>
      apiKey.isNotEmpty &&
      appId.isNotEmpty &&
      senderId.isNotEmpty &&
      projectId.isNotEmpty;
}

/// Chooses the implementation: Firebase on phones when configured.
PushService createPushService() {
  final phone =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  if (!phone || !FcmConfig.isSet) return NoopPushService();
  return FirebasePushService();
}

PushMessage? _toMessage(RemoteMessage m) {
  final type = m.data['type'];
  if (type == null) return null;
  return PushMessage(
    type: type,
    title: m.notification?.title ?? '',
    body: m.notification?.body ?? '',
    data: {for (final e in m.data.entries) e.key: '${e.value}'},
  );
}

class FirebasePushService implements PushService {
  final _foreground = StreamController<PushMessage>.broadcast();
  final _opened = StreamController<PushMessage>.broadcast();
  bool _started = false;

  @override
  Stream<PushMessage> get foreground => _foreground.stream;
  @override
  Stream<PushMessage> get opened => _opened.stream;

  @override
  Future<void> start(Future<void> Function(String? token) register) async {
    if (_started) return;
    _started = true;
    try {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: FcmConfig.apiKey,
          appId: FcmConfig.appId,
          messagingSenderId: FcmConfig.senderId,
          projectId: FcmConfig.projectId,
        ),
      );
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(); // Android 13+ and iOS
      // getToken/onTokenRefresh are marked deprecated in favour of
      // register()/onRegistered, which return a Firebase Installation ID. Our
      // backend sends with FCM HTTP v1 `message.token`, which takes the classic
      // registration token, so we keep the classic calls on purpose.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token != null) await register(token);
      // ignore: deprecated_member_use
      messaging.onTokenRefresh.listen(register);
      FirebaseMessaging.onMessage.listen((m) {
        final msg = _toMessage(m);
        if (msg != null) _foreground.add(msg);
      });
      FirebaseMessaging.onMessageOpenedApp.listen((m) {
        final msg = _toMessage(m);
        if (msg != null) _opened.add(msg);
      });
      final initial = await messaging.getInitialMessage();
      final msg = initial == null ? null : _toMessage(initial);
      if (msg != null) _opened.add(msg);
    } catch (e) {
      // Wrong keys, no Google services, simulator without APNs...: the game
      // works the same, only the push notifications are missing.
      debugPrint('Push notifications disabled: $e');
    }
  }
}
