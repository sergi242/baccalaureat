import 'package:material_ui/material_ui.dart';

/// 3D avatars (Microsoft Fluent Emoji, MIT licence) for the emoji ids
/// stored in profiles and on the server.
const avatarAssets = <String, String>{
  '🦊': 'fox',
  '🐼': 'panda',
  '🐯': 'tiger_face',
  '🦁': 'lion',
  '🐸': 'frog',
  '🐙': 'octopus',
  '🦄': 'unicorn',
  '🐲': 'dragon_face',
  '🐺': 'wolf',
  '🦉': 'owl',
  '🐵': 'monkey_face',
  '🐧': 'penguin',
  '🦈': 'shark',
  '🐝': 'honeybee',
  '👽': 'alien',
  '🤠': 'cowboy_hat_face',
  '👦': 'boy',
  '👧': 'girl',
  '👨': 'man',
  '👩': 'woman',
  '👴': 'old_man',
  '👵': 'old_woman',
  '🧔': 'person_beard',
  '👩‍🦰': 'woman_red_hair',
  '🧕': 'woman_with_headscarf',
  '👨‍🦱': 'man_curly_hair',
  '👩‍🦱': 'woman_curly_hair',
  '🤖': 'robot',
  '👾': 'alien_monster',
  '⚡': 'high_voltage',
  '🌙': 'crescent_moon',
  '🔥': 'fire',
  '🎧': 'headphone',
  '🥝': 'kiwi_fruit',
  '🦖': 't_rex',
};

/// Avatars offered in the profile editor, people first.
const avatarChoices = [
  '👦', '👧', '👨', '👩', '👨‍🦱', '👩‍🦱', '👩‍🦰', '🧔', '🧕', '👴', '👵', //
  '🦊', '🐼', '🐯', '🦁', '🐸', '🐙', '🦄', '🐲', '🐺', '🦉', '🐵', '🐧',
  '🦈', '🐝', '👽', '🤠',
];

/// Pastel tile behind an avatar, stable for a given avatar.
const _pastels = [
  Color(0xFFFFC4C4),
  Color(0xFFA8EBA6),
  Color(0xFFFFD98A),
  Color(0xFFCBC3FF),
  Color(0xFFA3E3FF),
  Color(0xFFFFBE94),
];

Color pastelFor(String avatar) =>
    _pastels[avatar.runes.fold(0, (a, b) => a + b) % _pastels.length];

String? avatarAsset(String avatar) {
  final name = avatarAssets[avatar];
  return name == null ? null : 'assets/avatars/$name.png';
}

/// A 3D icon from assets/icons (Fluent Emoji).
class Icon3D extends StatelessWidget {
  const Icon3D(this.name, {super.key, this.size = 40});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/icons/$name.png',
    width: size,
    height: size,
    filterQuality: FilterQuality.medium,
  );
}
