import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/dictionary.dart';
import '../../models/category.dart';
import '../../state/settings_controller.dart';
import '../../ui/helpers.dart';
import '../../ui/screens/settings_tab.dart' show addCategoryDialog;
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/neon.dart';
import '../../nearby/ui/duel_room_screen.dart' show hostNearbyRoom;
import 'online_gate.dart';

/// Private online game setup.
class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({super.key, this.teams = false, this.nearby = false});

  final bool teams;

  /// Hosts on this phone for people around instead of the server.
  final bool nearby;

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  late final SettingsController _settings = context.read<SettingsController>();
  late final Future<Dictionary> _dictionary = context.loadDictionary();
  late final Set<String> _selected = {..._settings.selectedCategories};
  late int _seconds = const [60, 90, 120, 180].contains(_settings.roundSeconds)
      ? _settings.roundSeconds
      : 90;
  late int _rounds = const [3, 5, 7, 10].contains(_settings.rounds)
      ? _settings.rounds
      : 5;
  late bool _teams = widget.teams;
  bool _fullAlphabet = false;
  late bool _excludeHard = _settings.excludeHardLetters;
  int _maxPlayers = 8;

  Future<void> _create(List<Category> all) async {
    final builtIn = all.where((c) => !c.custom && _selected.contains(c.id));
    final custom = all.where((c) => c.custom && _selected.contains(c.id));
    final body = <String, dynamic>{
      'language': context.gameLanguage,
      'mode': _teams ? 'teams' : 'classic',
      'category_ids': builtIn.map((c) => c.id).toList(),
      'custom_categories': custom.map((c) => c.name).take(5).toList(),
      'round_seconds': _seconds,
      'rounds': _rounds,
      'full_alphabet': _fullAlphabet,
      'exclude_hard': _excludeHard,
      'max_players': _maxPlayers,
    };
    _settings.update((s) {
      s.selectedCategories = [
        for (final c in all)
          if (_selected.contains(c.id)) c.id,
      ];
      s.roundSeconds = _seconds;
      s.rounds = _rounds;
    });
    final navigator = Navigator.of(context);
    if (widget.nearby) {
      await hostNearbyRoom(context, body);
    } else {
      await openRoom(context, (s) => s.createRoom(body));
    }
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final settings = context.watch<SettingsController>();
    return Scaffold(
      appBar: AppBar(title: Text(widget.nearby ? l.hostRoom : l.createRoom)),
      body: FutureBuilder<Dictionary>(
        future: _dictionary,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = [
            ...snap.data!.categories,
            for (final n in settings.customCategories)
              Category(id: Category.customId(n), name: n, custom: true),
          ];
          final count = all.where((c) => _selected.contains(c.id)).length;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    SectionTitle(
                      l.categories,
                      trailing: Pill(
                        l.categoriesCount(count),
                        color: count >= 3 ? AppColors.cyan : AppColors.red,
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in all)
                          FilterChip(
                            avatar: c.custom
                                ? const Icon(Icons.edit_rounded, size: 16)
                                : null,
                            label: Text(c.name),
                            selected: _selected.contains(c.id),
                            onSelected: (v) => setState(
                              () => v
                                  ? _selected.add(c.id)
                                  : _selected.remove(c.id),
                            ),
                          ),
                        ActionChip(
                          avatar: const Icon(
                            Icons.add_rounded,
                            color: AppColors.cyan,
                          ),
                          label: Text(l.addCategory),
                          onPressed: () async {
                            final name = await addCategoryDialog(context);
                            if (name != null) {
                              setState(
                                () => _selected.add(Category.customId(name)),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                    SectionTitle(l.timer),
                    _chips<int>(
                      [60, 90, 120, 180],
                      _seconds,
                      (v) => l.seconds(v),
                      (v) => _seconds = v,
                    ),
                    SectionTitle(l.roundsLabel),
                    GlassCard(
                      glow: _fullAlphabet ? AppColors.amber : null,
                      padding: EdgeInsets.zero,
                      child: SwitchListTile(
                        secondary: const Text(
                          'A→Z',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: AppColors.amber,
                          ),
                        ),
                        title: Text(l.fullAlphabet),
                        subtitle: Text(l.fullAlphabetDesc),
                        value: _fullAlphabet,
                        onChanged: (v) => setState(() => _fullAlphabet = v),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (!_fullAlphabet)
                      _chips<int>(
                        [3, 5, 7, 10],
                        _rounds,
                        (v) => '$v',
                        (v) => _rounds = v,
                      ),
                    SectionTitle(l.maxPlayers),
                    _chips<int>(
                      [2, 4, 6, 8, 10],
                      _maxPlayers,
                      (v) => '$v',
                      (v) => _maxPlayers = v,
                    ),
                    const SizedBox(height: 12),
                    GlassCard(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          SwitchListTile(
                            secondary: const Icon(Icons.groups_rounded),
                            title: Text(l.teamsToggle),
                            value: _teams,
                            onChanged: (v) => setState(() => _teams = v),
                          ),
                          if (!_fullAlphabet)
                            SwitchListTile(
                              secondary: const Icon(Icons.abc_rounded),
                              title: Text(l.hardLetters),
                              value: _excludeHard,
                              onChanged: (v) =>
                                  setState(() => _excludeHard = v),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: NeonButton(
                    label: l.create,
                    icon: Icons.add_rounded,
                    gradient: widget.nearby
                        ? AppColors.greenGradient
                        : AppColors.coolGradient,
                    onPressed: count >= 3 ? () => _create(all) : null,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _chips<T>(
    List<T> values,
    T selected,
    String Function(T) label,
    void Function(T) set,
  ) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final v in values)
        ChoiceChip(
          label: Text(label(v)),
          selected: v == selected,
          showCheckmark: false,
          onSelected: (_) => setState(() => set(v)),
        ),
    ],
  );
}
