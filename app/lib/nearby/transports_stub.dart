// Web build: no raw sockets and no Bluetooth plugins, nearby play is off.
import 'channel.dart';

const nearbySupported = false;

bool get directSupported => false;

Future<bool> ensureDirectPermissions() async => false;

List<HostListener> createHostListeners({
  bool wifi = true,
  bool direct = true,
}) => const [];

List<Discovery> createDiscoveries(
  String myName, {
  bool wifi = true,
  bool direct = true,
}) => const [];

Future<Channel> connectByAddress(String host, int port) =>
    throw UnsupportedError('nearby');

Future<List<String>> localAddresses() async => const [];

String newPlayerToken() => 'web';
