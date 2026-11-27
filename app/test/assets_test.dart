import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:petit_bac/game/bot.dart';
import 'package:petit_bac/models/game_mode.dart';
import 'package:petit_bac/state/profile_controller.dart';
import 'package:petit_bac/ui/helpers.dart';
import 'package:petit_bac/ui/widgets/avatars.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('every avatar is an SVG illustration, old emoji ids still map', () {
    for (final id in [...avatarChoices, ...botAvatars]) {
      expect(File(avatarAsset(id)).existsSync(), isTrue, reason: id);
    }
    for (final (_, avatar) in botNames) {
      expect(botAvatars, contains(avatar));
    }
    // Profiles saved before the SVG avatars stored an emoji.
    final legacy = avatarAsset('🦊');
    expect(legacy, startsWith('assets/avatars/p'));
    expect(avatarAsset('🦊'), legacy);
  });

  test('every icon used by modes, missions and trophies exists', () async {
    SharedPreferences.setMockInitialValues({});
    final profile = ProfileController(await SharedPreferences.getInstance());
    final names = {
      for (final m in GameMode.values) m.icon3d,
      for (final t in Trophy.values) t.icon,
      for (var d = 1; d <= 60; d++)
        for (final m in profile.missions(DateTime(2026, 1, d))) m.icon,
    };
    for (final n in names) {
      expect(File('assets/icons/$n.svg').existsSync(), isTrue, reason: n);
    }
    // Every Icon3D('name') written in the code has its file.
    final used = RegExp(r"Icon3D\(\s*'([a-z_]+)'");
    for (final f in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      for (final m in used.allMatches(f.readAsStringSync())) {
        expect(
          File('assets/icons/${m[1]}.svg').existsSync(),
          isTrue,
          reason: '${f.path}: ${m[1]}',
        );
      }
    }
  });
}
