import 'package:material_ui/material_ui.dart';

import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/avatars.dart';
import '../../ui/widgets/neon.dart';
import '../countries.dart';

/// Language used for country names (the app language, English if unknown).
String countryLang(BuildContext context) {
  final code = Localizations.localeOf(context).languageCode;
  return const {'fr', 'en', 'es', 'pt'}.contains(code) ? code : 'en';
}

/// Full-screen searchable list: flag and name, one country per row.
/// Returns the chosen ISO code.
Future<String?> pickCountry(BuildContext context, {String? current}) =>
    Navigator.of(context, rootNavigator: true).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => CountryPickerScreen(current: current),
      ),
    );

class CountryPickerScreen extends StatefulWidget {
  const CountryPickerScreen({super.key, this.current});

  final String? current;

  @override
  State<CountryPickerScreen> createState() => _CountryPickerScreenState();
}

class _CountryPickerScreenState extends State<CountryPickerScreen> {
  String _query = '';

  String _plain(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[àâä]'), 'a')
      .replaceAll(RegExp('[îï]'), 'i')
      .replaceAll(RegExp('[ôö]'), 'o')
      .replaceAll(RegExp('[ùûü]'), 'u')
      .replaceAll('ç', 'c');

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = countryLang(context);
    final q = _plain(_query.trim());
    final codes = [
      for (final c in sortedCountries(lang))
        if (q.isEmpty ||
            _plain(countryName(c, lang)).contains(q) ||
            c.toLowerCase() == q)
          c,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.yourCountry)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: l.searchCountry,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: codes.isEmpty
                  ? Center(child: Text(l.noCountryFound))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: codes.length,
                      itemBuilder: (context, i) {
                        final c = codes[i];
                        final selected = c == widget.current;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: GlassCard(
                            glow: selected ? AppColors.amber : null,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            onTap: () => Navigator.pop(context, c),
                            child: Row(
                              children: [
                                FlagIcon(c, size: 40),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    countryName(c, lang),
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (selected)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.amber,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The chosen country as a big tappable card (opens the picker).
class CountryCard extends StatelessWidget {
  const CountryCard({super.key, required this.code, required this.onChanged});

  final String? code;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return GlassCard(
      glow: AppColors.cyan,
      padding: const EdgeInsets.all(16),
      onTap: () async {
        final picked = await pickCountry(context, current: code);
        if (picked != null) onChanged(picked);
      },
      child: Row(
        children: [
          FlagIcon(code, size: 64),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  code == null
                      ? l.chooseCountry
                      : countryName(code, countryLang(context)),
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  l.changeCountry,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: 30),
        ],
      ),
    );
  }
}
