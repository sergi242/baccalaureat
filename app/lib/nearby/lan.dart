/// Nearby play: one protocol (RoomServer / ChannelTransport) over Wi-Fi
/// (dart:io sockets, everywhere) and Bluetooth (Android with Android, iPhone
/// with iPhone). The web build gets stubs.
library;

export 'channel.dart';
export 'channel_transport.dart';
export 'local_engine.dart';
export 'nearby_room.dart';
export 'room_server.dart';
export 'transports_stub.dart' if (dart.library.io) 'transports_io.dart';
