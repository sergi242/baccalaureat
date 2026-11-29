import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/dictionary.dart';
import '../../models/category.dart';
import '../../nearby/ui/duel_room_screen.dart' show hostNearbyRoom;
import '../../state/settings_controller.dart';
import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/category_dialog.dart';
import '../../ui/widgets/choice_cards.dart';
import '../../ui/widgets/states.dart';
import '../../ui/widgets/wizard.dart';
import 'online_gate.dart';

/// Guided creation of a private room, online or for people nearby: type,
/// categories, rules, summary.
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
  late final WizardData _data = WizardData(
    widget.nearby ? 'room.nearby' : 'room.online',
    defaults: {
      'mode': widget.teams ? 'teams' : 'classic',
      'cats': _settings.selectedCategories,
      'seconds': const [60, 90, 120, 180].contains(_settings.roundSeconds)
          ? _settings.roundSeconds
          : 90,
      'rounds': const [3, 5, 7, 10].contains(_settings.rounds)
          ? _settings.rounds
          : 5,
      'full': false,
      'hard': _settings.excludeHardLetters,
      'max': 8,
    },
  );

  @override
  void dispose() {
    _data.dispose();
    super.dispose();
  }

  List<Category> _all(Dictionary d) => [
    ...d.categories,
    for (final n in _settings.customCategories)
      Category(id: Category.customId(n), name: n, custom: true),
  ];

  Future<bool> _create(Dictionary dictionary) async {
    final all = _all(dictionary);
    final chosen = _data.getList('cats').toSet();
    final builtIn = all.where((c) => !c.custom && chosen.contains(c.id));
    final custom = all.where((c) => c.custom && chosen.contains(c.id));
    final full = _data.get('full', false);
    final body = <String, dynamic>{
      'language': context.gameLanguage,
      'mode': _data.get('mode', 'classic'),
      'category_ids': builtIn.map((c) => c.id).toList(),
      'custom_categories': custom.map((c) => c.name).take(5).toList(),
      'round_seconds': _data.get('seconds', 90),
      'rounds': _data.get('rounds', 5),
      'full_alphabet': full,
      'exclude_hard': _data.get('hard', true),
      'max_players': _data.get('max', 8),
    };
    _settings.update((s) {
      s.selectedCategories = [
        for (final c in all)
          if (chosen.contains(c.id)) c.id,
      ];
      s.roundSeconds = _data.get('seconds', 90);
      s.rounds = _data.get('rounds', 5);
    });
    final ok = widget.nearby
        ? await hostNearbyRoom(context, body)
        : await openRoom(context, (s) => s.createRoom(body));
    // The room was played: leave the wizard behind it.
    if (ok && mounted) Navigator.of(context).pop();
    return ok;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FutureBuilder<Dictionary>(
      future: _dictionary,
      builder: (context, snap) {
        if (!snap.hasData) {
          return Scaffold(body: LoadingView(message: l.loading));
        }
        final dictionary = snap.data!;
        final gradient = widget.nearby
            ? AppColors.greenGradient
            : AppColors.coolGradient;
        return WizardScaffold(
          title: widget.nearby ? l.hostRoom : l.createRoom,
          data: _data,
          finishLabel: l.create,
          finishGradient: gradient,
          onFinish: () => _create(dictionary),
          steps: [
            WizardStepDef(
              title: l.wizTypeQ,
              builder: (context) => Column(
                children: [
                  ChoiceCard(
                    title: l.wizModeSolo,
                    subtitle: l.typeClassicDesc,
                    icon: 'person',
                    selected: _data.get('mode', 'classic') == 'classic',
                    onTap: () => _data.set('mode', 'classic'),
                  ),
                  const SizedBox(height: 12),
                  ChoiceCard(
                    title: l.wizModeTeams,
                    subtitle: l.typeTeamsDesc,
                    icon: 'team',
                    selected: _data.get('mode', 'classic') == 'teams',
                    onTap: () => _data.set('mode', 'teams'),
                  ),
                ],
              ),
            ),
            WizardStepDef(
              title: l.wizCategoriesQ,
              subtitle: l.wizCategoriesHint,
              valid: () => _data.getList('cats').length >= 3,
              builder: (context) => CategoryStepBody(
                all: _all(dictionary),
                selected: _data.getList('cats').toSet(),
                onChanged: (s) => _data.set('cats', s.toList()),
                onAddCustom: () async {
                  final name = await addCategoryDialog(context);
                  if (name != null) {
                    _data.set('cats', [
                      ..._data.getList('cats'),
                      Category.customId(name),
                    ]);
                  }
                },
              ),
            ),
            WizardStepDef(title: l.wizRulesQ, builder: (context) => _rules(l)),
            WizardStepDef(
              title: l.wizReadyQ,
              subtitle: l.wizRecapIntro,
              builder: (context) => _recap(l, dictionary),
            ),
          ],
        );
      },
    );
  }

  Widget _rules(dynamic l) {
    final full = _data.get('full', false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.wizTimerQ,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        ValueTiles<int>(
          values: const [60, 90, 120, 180],
          selected: _data.get('seconds', 90),
          label: (v) => l.seconds(v),
          onChanged: (v) => _data.set('seconds', v),
        ),
        const SizedBox(height: 22),
        Text(
          l.wizRoundsQ,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        ChoiceCard(
          title: l.fullAlphabet,
          subtitle: l.fullAlphabetDesc,
          icon: 'library',
          selected: full,
          onTap: () => _data.set('full', !full),
        ),
        if (!full) ...[
          const SizedBox(height: 12),
          ValueTiles<int>(
            values: const [3, 5, 7, 10],
            selected: _data.get('rounds', 5),
            label: (v) => '$v',
            onChanged: (v) => _data.set('rounds', v),
          ),
        ],
        const SizedBox(height: 22),
        Text(
          l.maxPlayers,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        ValueTiles<int>(
          values: const [2, 4, 6, 8, 10],
          selected: _data.get('max', 8),
          label: (v) => '$v',
          onChanged: (v) => _data.set('max', v),
        ),
        if (!full) ...[
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.hardLetters),
            value: _data.get('hard', true),
            onChanged: (v) => _data.set('hard', v),
          ),
        ],
      ],
    );
  }

  Widget _recap(dynamic l, Dictionary dictionary) {
    final names = [
      for (final c in _all(dictionary))
        if (_data.getList('cats').contains(c.id)) c.name,
    ];
    final teams = _data.get('mode', 'classic') == 'teams';
    return Column(
      children: [
        RecapRow(l.wizTypeQ, teams ? l.wizModeTeams : l.wizModeSolo),
        RecapRow(
          l.categories,
          '${names.length} · ${names.take(3).join(', ')}${names.length > 3 ? '…' : ''}',
        ),
        RecapRow(l.timer, l.seconds(_data.get('seconds', 90))),
        RecapRow(
          l.roundsLabel,
          _data.get('full', false) ? 'A → Z' : '${_data.get('rounds', 5)}',
        ),
        RecapRow(l.maxPlayers, '${_data.get('max', 8)}'),
      ],
    );
  }
}
