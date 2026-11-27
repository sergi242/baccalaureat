/// Local network play. Uses dart:io sockets on phones; a stub on the web.
library;

export 'lan_stub.dart' if (dart.library.io) 'lan_io.dart';
export 'local_engine.dart';
export 'nearby_room.dart';
