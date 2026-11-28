import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;

import 'bluetooth_android.dart';
import 'bluetooth_ios.dart';
import 'channel.dart';
import 'lan_io.dart';
import 'room_server.dart' show randomId;

export 'lan_io.dart' show localAddresses;

/// Phones: Wi-Fi nearby play works everywhere.
const nearbySupported = true;

/// Bluetooth (no network) between Android phones, and between iPhones.
bool get directSupported =>
    defaultTargetPlatform == TargetPlatform.android ||
    defaultTargetPlatform == TargetPlatform.iOS;

/// Asks the permissions Bluetooth play needs. iOS asks by itself (the local
/// network prompt appears at first use).
Future<bool> ensureDirectPermissions() async =>
    defaultTargetPlatform == TargetPlatform.android
    ? ensureNearbyPermissions()
    : true;

/// Technologies this phone can host a room on.
List<HostListener> createHostListeners({
  bool wifi = true,
  bool direct = true,
}) => [
  if (wifi) LanHostListener(),
  if (direct && defaultTargetPlatform == TargetPlatform.android)
    NearbyHostListener(),
  if (direct && defaultTargetPlatform == TargetPlatform.iOS) MpcHostListener(),
];

/// Technologies this phone can look for rooms on.
List<Discovery> createDiscoveries(
  String myName, {
  bool wifi = true,
  bool direct = true,
}) => [
  if (wifi) LanDiscovery(),
  if (direct && defaultTargetPlatform == TargetPlatform.android)
    NearbyDiscovery(myName),
  if (direct && defaultTargetPlatform == TargetPlatform.iOS) MpcDiscovery(),
];

Future<Channel> connectByAddress(String host, int port) =>
    WsChannel.connect(host, port);

String newPlayerToken() => randomId();
