import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:petit_bac/nearby/channel.dart';

RoomAdvert _advert(String id, {int players = 1, String name = 'Sam'}) =>
    RoomAdvert(
      id: id,
      name: name,
      avatar: 'p01',
      players: players,
      max: 8,
      status: 'waiting',
      lang: 'fr',
    );

class _FakeDiscovery implements Discovery {
  _FakeDiscovery(this.tech, {this.failToStart = false});

  @override
  final NearbyTech tech;
  final bool failToStart;
  final _out = StreamController<List<DiscoveredRoom>>.broadcast();
  bool stopped = false;

  void emit(List<DiscoveredRoom> rooms) => _out.add(rooms);

  @override
  Stream<List<DiscoveredRoom>> get rooms => _out.stream;
  @override
  Future<void> start() async {
    if (failToStart) throw StateError('permission refused');
  }

  @override
  Future<void> stop() async => stopped = true;
}

Future<Channel> _noChannel() => throw StateError('not used');

void main() {
  group('Chunker', () {
    test('splits a big message and puts it back together', () {
      final text = List.generate(2000, (i) => 'mot é$i').join(' ');
      final sender = Chunker(1024);
      final receiver = Chunker(1024);
      final frames = sender.split(text);
      expect(frames.length, greaterThan(10));
      expect(frames.every((f) => f.length <= 1024), isTrue);
      String? out;
      for (final f in frames) {
        out = receiver.add(f) ?? out;
      }
      expect(out, text); // multi-byte characters cut between frames survive
    });

    test('frames may arrive in any order and interleave', () {
      final sender = Chunker(100);
      final receiver = Chunker(100);
      final a = 'a' * 450;
      final b = 'b' * 300;
      final fa = sender.split(a);
      final fb = sender.split(b);
      final mixed = <Uint8List>[...fa, ...fb]..shuffle();
      final got = <String>[];
      for (final f in mixed) {
        final m = receiver.add(f);
        if (m != null) got.add(m);
      }
      expect(got.toSet(), {a, b});
    });

    test(
      'a small message is one frame; garbage and cut messages are harmless',
      () {
        final c = Chunker(32 * 1024);
        expect(c.split('{"type":"hello"}').length, 1);
        expect(c.add(Uint8List.fromList([1, 2, 3])), isNull);
        expect(c.add(Uint8List.fromList('9:5/3|x'.codeUnits)), isNull);
        final frames = Chunker(60).split('x' * 200);
        expect(c.add(frames.first), isNull); // never completed
        c.clear();
      },
    );
  });

  group('RoomAdvert', () {
    test('compact form round-trips and fits 63 bytes', () {
      final ad = _advert('abcdefgh1234', players: 3, name: 'Mamie|Lou');
      final back = RoomAdvert.fromCompact(ad.toCompact())!;
      expect(back.id, 'abcdefgh'); // short id on the radio
      expect(back.players, 3);
      expect(back.name, 'Mamie|Lou');
      expect(back.open, isTrue);
      final long = _advert(
        'abcdefgh1234',
        name: 'Très long pseudo avec des accents éèà',
      );
      expect(long.toCompact().codeUnits.length, lessThanOrEqualTo(63));
      expect(RoomAdvert.fromCompact('garbage'), isNull);
    });

    test('json form (Wi-Fi beacons)', () {
      final ad = _advert('abcdefgh1234');
      expect(RoomAdvert.fromJson(ad.toJson())!.id, 'abcdefgh1234');
      expect(RoomAdvert.fromJson({'id': 1}), isNull);
    });
  });

  group('MergedDiscovery', () {
    test(
      'one room found on Wi-Fi and Bluetooth is shown once, with both routes',
      () async {
        final wifi = _FakeDiscovery(NearbyTech.wifi);
        final bt = _FakeDiscovery(NearbyTech.bluetooth);
        final merged = MergedDiscovery([wifi, bt]);
        await merged.start();
        final seen = <List<DiscoveredRoom>>[];
        merged.rooms.listen(seen.add);

        final now = DateTime.now();
        wifi.emit([
          DiscoveredRoom(_advert('X'), {NearbyTech.wifi: _noChannel}, now),
        ]);
        bt.emit([
          DiscoveredRoom(_advert('X', players: 2), {
            NearbyTech.bluetooth: _noChannel,
          }, now.add(const Duration(seconds: 1))),
          DiscoveredRoom(_advert('Y', name: 'Tom'), {
            NearbyTech.bluetooth: _noChannel,
          }, now),
        ]);
        await Future<void>.delayed(Duration.zero);

        final rooms = merged.current;
        expect(rooms.length, 2);
        final x = rooms.firstWhere((r) => r.advert.id == 'X');
        expect(x.techs, {NearbyTech.wifi, NearbyTech.bluetooth});
        expect(x.advert.players, 2); // freshest advert wins
        expect(rooms.firstWhere((r) => r.advert.id == 'Y').techs, {
          NearbyTech.bluetooth,
        });
        expect(seen, isNotEmpty);

        // A room that disappears from one technology keeps the other route.
        wifi.emit([]);
        await Future<void>.delayed(Duration.zero);
        expect(merged.current.firstWhere((r) => r.advert.id == 'X').techs, {
          NearbyTech.bluetooth,
        });
        await merged.stop();
        expect(wifi.stopped && bt.stopped, isTrue);
      },
    );

    test('connects over Wi-Fi first, then falls back to Bluetooth', () async {
      final order = <NearbyTech>[];
      final (wifiSide, _) = memoryChannelPair();
      final (btSide, _) = memoryChannelPair();
      final room = DiscoveredRoom(_advert('X'), {
        NearbyTech.bluetooth: () async {
          order.add(NearbyTech.bluetooth);
          return btSide;
        },
        NearbyTech.wifi: () async {
          order.add(NearbyTech.wifi);
          return wifiSide;
        },
      }, DateTime.now());
      expect(await room.connect(), same(wifiSide));
      expect(order, [NearbyTech.wifi]);

      order.clear();
      final flaky = DiscoveredRoom(_advert('X'), {
        NearbyTech.wifi: () async {
          order.add(NearbyTech.wifi);
          throw StateError('wifi down');
        },
        NearbyTech.bluetooth: () async {
          order.add(NearbyTech.bluetooth);
          return btSide;
        },
      }, DateTime.now());
      expect(await flaky.connect(), same(btSide));
      expect(order, [NearbyTech.wifi, NearbyTech.bluetooth]);
    });

    test(
      'a technology that fails to start is reported, the others still work',
      () async {
        final wifi = _FakeDiscovery(NearbyTech.wifi);
        final bt = _FakeDiscovery(NearbyTech.bluetooth, failToStart: true);
        final merged = MergedDiscovery([wifi, bt]);
        await merged.start();
        expect(merged.failures.keys, [NearbyTech.bluetooth]);
        wifi.emit([
          DiscoveredRoom(_advert('X'), {
            NearbyTech.wifi: _noChannel,
          }, DateTime.now()),
        ]);
        await Future<void>.delayed(Duration.zero);
        expect(merged.current.length, 1);
        await merged.stop();
      },
    );
  });

  test('memory channels deliver in order and close both sides', () async {
    final (a, b) = memoryChannelPair();
    final got = <String>[];
    b.messages.listen(got.add);
    a.send('1');
    a.send('2');
    await Future<void>.delayed(Duration.zero);
    expect(got, ['1', '2']);
    await a.close();
    await b.done;
    await a.done; // closed from both sides
  });
}
