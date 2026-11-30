import 'package:flutter_svg/flutter_svg.dart';

import '../../online/countries.dart';

import 'package:material_ui/material_ui.dart';

/// Player avatars: SVG illustrations generated with DiceBear
/// ("Avataaars" for players, "Bottts" robots for the AI), see
/// assets/avatars/LICENSE.txt.
final avatarChoices = [
  for (var i = 1; i <= 24; i++) 'p${i.toString().padLeft(2, '0')}',
];
final botAvatars = [for (var i = 1; i <= 8; i++) 'bot$i'];

final _known = {...avatarChoices, ...botAvatars};

/// SVG of an avatar id. Old profiles stored an emoji: they get a stable
/// illustrated avatar instead.
/// Where profile pictures are served (avatars like `photo:ID:VERSION`).
/// Set by the online session from the server address.
class AvatarPhotos {
  static String baseUrl = '';

  static String? url(String avatar) {
    if (!avatar.startsWith('photo:') || baseUrl.isEmpty) return null;
    final parts = avatar.split(':');
    if (parts.length < 3) return null;
    return '$baseUrl/api/users/${parts[1]}/photo?v=${parts[2]}';
  }
}

String avatarAsset(String id) {
  if (_known.contains(id)) return 'assets/avatars/$id.svg';
  final hash = id.runes.fold(0, (a, b) => (a * 31 + b) & 0x7fffffff);
  return 'assets/avatars/${avatarChoices[hash % avatarChoices.length]}.svg';
}

const _pastels = [
  Color(0xFFFFC4C4),
  Color(0xFFA8EBA6),
  Color(0xFFFFD98A),
  Color(0xFFCBC3FF),
  Color(0xFFA3E3FF),
  Color(0xFFFFBE94),
];

/// Pastel tile behind an avatar, stable for a given avatar.
Color pastelFor(String avatar) =>
    _pastels[avatar.runes.fold(0, (a, b) => a + b) % _pastels.length];

/// Colored icon (Fluent UI System Icons, color variant, MIT) from
/// assets/icons/NAME.svg.
class Icon3D extends StatelessWidget {
  const Icon3D(this.name, {super.key, this.size = 40});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset('assets/icons/$name.svg', width: size, height: size);
}

/// Round country flag (circle-flags, MIT).
class FlagIcon extends StatelessWidget {
  const FlagIcon(this.country, {super.key, this.size = 18});

  final String? country;
  final double size;

  @override
  Widget build(BuildContext context) {
    final code = country;
    final file = isKnownCountry(code) ? code!.toLowerCase() : 'xx';
    return SvgPicture.asset(
      'assets/flags/$file.svg',
      width: size,
      height: size,
    );
  }
}

/// Name followed by a small round flag.
class NameWithFlag extends StatelessWidget {
  const NameWithFlag(this.name, this.country, {super.key, this.style});

  final String name;
  final String? country;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final size = (style?.fontSize ?? 16) * 0.95;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: name),
          if (country != null) ...[
            const TextSpan(text: '  '),
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: FlagIcon(country, size: size),
            ),
          ],
        ],
      ),
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Gold / silver / bronze medal with the rank number.
class Medal extends StatelessWidget {
  const Medal(this.rank, {super.key, this.size = 34});

  final int rank;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = switch (rank) {
      1 => const [Color(0xFFFFE27A), Color(0xFFF5A623)],
      2 => const [Color(0xFFF2F4F8), Color(0xFFA7B0C0)],
      3 => const [Color(0xFFFFC59E), Color(0xFFC8743B)],
      _ => const [Color(0x55FFFFFF), Color(0x33FFFFFF)],
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white, width: size * 0.07),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), offset: Offset(0, 2)),
        ],
      ),
      child: Text(
        '$rank',
        style: TextStyle(
          fontSize: size * 0.5,
          fontWeight: FontWeight.w700,
          color: rank <= 3 ? const Color(0xFF4A2A00) : Colors.white,
        ),
      ),
    );
  }
}
