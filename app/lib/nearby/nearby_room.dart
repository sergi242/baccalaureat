/// A room announced on the local network.
class NearbyRoom {
  NearbyRoom({
    required this.id,
    required this.host,
    required this.port,
    required this.name,
    required this.avatar,
    required this.players,
    required this.maxPlayers,
    required this.status,
    required this.language,
    required this.seen,
  });

  /// Random id of the hosting session.
  final String id;
  final String host;
  final int port;
  final String name;
  final String avatar;
  final int players;
  final int maxPlayers;
  final String status;
  final String language;
  final DateTime seen;

  bool get open => status == 'waiting' && players < maxPlayers;
}

const nearbyPort = 47800;
const nearbyDiscoveryPort = 47801;
