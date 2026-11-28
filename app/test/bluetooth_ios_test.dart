import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:petit_bac/nearby/bluetooth_ios.dart';
import 'package:petit_bac/nearby/channel.dart';

/// The Swift plugin is replaced by a fake: the Dart side (events, chunking,
/// invitations) is what can be tested here. The native code is not.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const method = MethodChannel('petitbac/mpc');
  const events = EventChannel('petitbac/mpc/events');

  final calls = <MethodCall>[];
  MockStreamHandlerEventSink? native;

  void fromNative(Map<String, Object?> event) => native!.success(event);

  setUpAll(() {
    messenger.setMockStreamHandler(
      events,
      MockStreamHandler.inline(onListen: (args, sink) => native = sink),
    );
    messenger.setMockMethodCallHandler(method, (call) async {
      calls.add(call);
      if (call.method == 'invite') {
        // The host accepts: the session connects a moment later.
        Timer(const Duration(milliseconds: 10), () {
          fromNative({'type': 'connected', 'peerId': call.arguments['peerId']});
        });
      }
      return null;
    });
  });

  setUp(calls.clear);

  test('guest: finds a room, invites the host, talks in chunks', () async {
    final discovery = MpcDiscovery();
    final found = Completer<List<DiscoveredRoom>>();
    discovery.rooms.listen((r) {
      if (r.isNotEmpty && !found.isCompleted) found.complete(r);
    });
    await discovery.start();
    expect(calls.map((c) => c.method), contains('browse'));

    const ad = RoomAdvert(
      id: 'abcdefgh',
      name: 'Sam',
      avatar: 'p01',
      players: 2,
      max: 8,
      status: 'waiting',
      lang: 'fr',
    );
    fromNative({'type': 'found', 'peerId': 'pb-host', 'info': ad.toCompact()});
    final room = (await found.future).single;
    expect(room.advert.name, 'Sam');
    expect(room.techs, {NearbyTech.bluetooth});

    final channel = await room.connect();
    expect(calls.map((c) => c.method), contains('invite'));

    // Sending goes out as framed bytes.
    channel.send('{"type":"hello"}');
    await Future<void>.delayed(Duration.zero);
    final sent = calls.lastWhere((c) => c.method == 'send');
    expect(sent.arguments['peerId'], 'pb-host');
    expect(
      utf8.decode(sent.arguments['data'] as Uint8List),
      endsWith('{"type":"hello"}'),
    );

    // A big reply arrives in several frames.
    final big = jsonEncode({'room': 'x' * 150000});
    final got = <String>[];
    channel.messages.listen(got.add);
    final frames = Chunker(60 * 1024).split(big);
    expect(frames.length, greaterThan(2));
    for (final f in frames.reversed) {
      fromNative({'type': 'data', 'peerId': 'pb-host', 'data': f});
    }
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(got, [big]);

    // The room vanishes from the radar, then the link drops.
    fromNative({'type': 'lost', 'peerId': 'pb-host'});
    fromNative({'type': 'disconnected', 'peerId': 'pb-host'});
    await channel.done;
    await discovery.stop();
    expect(calls.map((c) => c.method), contains('stopBrowse'));
  });

  test(
    'host: advertises, hands out a channel per guest, re-advertises',
    () async {
      final listener = MpcHostListener();
      const ad = RoomAdvert(
        id: 'abcdefgh',
        name: 'Sam',
        avatar: 'p01',
        players: 1,
        max: 8,
        status: 'waiting',
        lang: 'fr',
      );
      await listener.start(ad);
      expect(calls.first.method, 'advertise');
      expect(calls.first.arguments['info'], ad.toCompact());

      final guest = Completer<Channel>();
      listener.channels.listen(guest.complete);
      fromNative({'type': 'connected', 'peerId': 'pb-guest1'});
      final channel = await guest.future;
      final got = Completer<String>();
      channel.messages.listen(got.complete);
      fromNative({
        'type': 'data',
        'peerId': 'pb-guest1',
        'data': Chunker(60 * 1024).split('hi').single,
      });
      expect(await got.future, 'hi');

      await listener.update(
        const RoomAdvert(
          id: 'abcdefgh',
          name: 'Sam',
          avatar: 'p01',
          players: 2,
          max: 8,
          status: 'waiting',
          lang: 'fr',
        ),
      );
      expect(calls.last.method, 'advertise'); // only the advertiser restarts
      expect((calls.last.arguments['info'] as String).contains('|2|'), isTrue);

      await listener.stop();
      expect(calls.last.method, 'stop');
    },
  );
}
