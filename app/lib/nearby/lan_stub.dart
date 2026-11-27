// Web build: no raw sockets, nearby games are unavailable.
import '../online/models.dart';
import '../online/transport.dart';
import 'local_engine.dart';
import 'nearby_room.dart';

const lanSupported = false;

Future<List<String>> localAddresses() async => const [];

String newPlayerToken() => 'web';

class LanHost {
  LanHost(this.engine, {required this.name, required this.avatar});
  final LocalRoomEngine engine;
  final String name;
  final String avatar;
  int get port => 0;
  Future<void> start({int port = nearbyPort}) =>
      throw UnsupportedError('nearby');
  Future<void> stop() async {}
}

class LanDiscovery {
  Stream<List<NearbyRoom>> get rooms => const Stream.empty();
  List<NearbyRoom> get current => const [];
  Future<void> start() async {}
  void stop() {}
}

abstract class LanTransport implements RoomTransport {
  static Future<(LanTransport, RoomBundle)> connect({
    required String host,
    required int port,
    required String name,
    required String avatar,
    required String token,
  }) => throw UnsupportedError('nearby');
}
