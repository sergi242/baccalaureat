import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

enum Sound {
  tap,
  pop,
  draw,
  start,
  stop,
  tick,
  correct,
  wrong,
  win,
  lose,
  message,
  record,
}

/// Short game sounds. Never throws: a phone without audio just stays silent.
class Sfx {
  Sfx._();

  /// Mirrors the "Sound" setting.
  static bool enabled = true;

  static final _players = <Sound, AudioPlayer>{};

  static Future<void> play(Sound sound) async {
    if (!enabled) return;
    try {
      final player = _players.putIfAbsent(sound, () {
        final p = AudioPlayer();
        p.setPlayerMode(PlayerMode.lowLatency);
        p.setReleaseMode(ReleaseMode.stop);
        return p;
      });
      await player.stop();
      await player.play(AssetSource('sounds/${sound.name}.wav'), volume: 0.7);
    } catch (e) {
      debugPrint('Sfx ${sound.name}: $e');
    }
  }
}
