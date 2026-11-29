import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/dictionary.dart';
import '../../l10n/app_localizations.dart';
import '../../models/category.dart';
import '../../models/game_mode.dart';
import '../../state/settings_controller.dart';
import '../game_launcher.dart';
import '../helpers.dart';
import '../widgets/avatars.dart';
import '../widgets/category_dialog.dart';
import '../widgets/choice_cards.dart';
import '../widgets/neon.dart';
import '../widgets/states.dart';
import '../widgets/wizard.dart';
import 'game_screen.dart';

/// Guided setup of an offline game: categories, rules, opponents, summary.
class SetupWizardScreen extends StatefulWidget {
  const SetupWizardScreen({super.key, required this.mode});

  final GameMode mode;

  @override
  State<SetupWizardScreen> createState() => _SetupWizardScreenState();
}

class _SetupWizardScreenState extends State<SetupWizardScreen> {
  late final SettingsController _settings = context.read<SettingsController>();
  late final Future<Dictionary> _dictionary = context.loadDictionary();
  late final WizardData _data = WizardData(
    'setup.${widget.mode.name}',
    defaults: {
      'cats': _settings.selectedCategories,
      'seconds': const [60, 90, 120, 180].contains(_settings.roundSeconds)
          ? _settings.roundSeconds
          : 90,
      'rounds': const [3, 5, 7, 10].contains(_settings.rounds)
          ? _settings.rounds
          : 5,
      'full': false,
      'bots': switch (widget.mode) {
        GameMode.duel => 1,
        GameMode.battleRoyale => 5,
        GameMode.survival => 0,
        _ => _settings.botCount.clamp(1, 5),
      },
      'difficulty': _settings.difficulty,
      'hard': _settings.excludeHardLetters,
    },
  );

  bool get _hasRounds =>
      widget.mode == GameMode.classic || widget.mode == GameMode.duel;
  bool get _hasBots => widget.mode != GameMode.survival;
  bool get _chooseBots =>
      widget.mode == GameMode.classic || widget.mode == GameMode.battleRoyale;

  @override
  void dispose() {
    _data.dispose();
    super.dispose();
  }

  List<Category> _all(Dictionary dictionary) => [
    ...dictionary.categories,
    for (final n in _settings.customCategories)
      Category(id: Category.customId(n), name: n, custom: true),
  ];

  Future<bool> _start(Dictionary dictionary) async {
    final all = _all(dictionary);
    final chosen = _data.getList('cats').toSet();
    final ordered = [
      for (final c in all)
        if (chosen.contains(c.id)) c.id,
    ];
    final seconds = _data.get('seconds', 90);
    final rounds = _data.get('rounds', 5);
    final full = _hasRounds && _data.get('full', false);
    final bots = _data.get('bots', 3);
    final difficulty = difficultyFromName(_data.get('difficulty', 'medium'));
    final hard = _data.get('hard', true);
    _settings.update((s) {
      s.selectedCategories = ordered;
      s.roundSeconds = seconds;
      if (_hasRounds) s.rounds = rounds;
      if (widget.mode == GameMode.classic) s.botCount = bots;
      s.difficulty = difficulty.name;
      s.excludeHardLetters = hard;
    });
    final config = GameConfig(
      mode: widget.mode,
      categoryIds: ordered,
      roundSeconds: seconds,
      rounds: full ? allLetters.length : rounds,
      botCount: _hasBots ? bots : 0,
      difficulty: difficulty,
      letters: full ? allLetters : _settings.letters,
      fullAlphabet: full,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(config: config, dictionary: dictionary),
      ),
    );
    return true;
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
        final mode = widget.mode;
        return WizardScaffold(
          title: mode.title(l),
          data: _data,
          finishLabel: l.startGame,
          finishGradient: mode.gradient,
          onFinish: () => _start(dictionary),
          steps: [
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
            if (_hasBots)
              WizardStepDef(
                title: l.wizOpponentsQ,
                subtitle: l.wizOpponentsHint,
                builder: (context) => _opponents(l),
              ),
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

  Widget _rules(AppLocalizations l) {
    final full = _hasRounds && _data.get('full', false);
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
        if (_hasRounds) ...[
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
        ],
        if (!full) ...[
          const SizedBox(height: 18),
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

  Widget _opponents(AppLocalizations l) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_chooseBots) ...[
          Text(
            l.opponents,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          ValueTiles<int>(
            values: widget.mode == GameMode.classic
                ? const [1, 2, 3, 4, 5]
                : const [3, 4, 5, 6, 7],
            selected: _data.get('bots', 3),
            label: (v) => '$v',
            onChanged: (v) => _data.set('bots', v),
          ),
          const SizedBox(height: 22),
        ],
        Text(
          l.difficulty,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        for (final d in BotDifficulty.values) ...[
          ChoiceCard(
            title: d.label(l),
            icon: switch (d) {
              BotDifficulty.easy => 'heart',
              BotDifficulty.medium => 'gauge',
              BotDifficulty.hard => 'shield',
            },
            selected: _data.get('difficulty', 'medium') == d.name,
            onTap: () => _data.set('difficulty', d.name),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _recap(AppLocalizations l, Dictionary dictionary) {
    final names = [
      for (final c in _all(dictionary))
        if (_data.getList('cats').contains(c.id)) c.name,
    ];
    final full = _hasRounds && _data.get('full', false);
    return Column(
      children: [
        GlassCard(
          gradient: widget.mode.gradient,
          child: Row(
            children: [
              Icon3D(widget.mode.icon3d, size: 54),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  widget.mode.title(l),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        RecapRow(
          l.categories,
          '${names.length} · ${names.take(3).join(', ')}${names.length > 3 ? '…' : ''}',
        ),
        RecapRow(l.timer, l.seconds(_data.get('seconds', 90))),
        if (_hasRounds)
          RecapRow(l.roundsLabel, full ? 'A → Z' : '${_data.get('rounds', 5)}'),
        if (_hasBots) ...[
          if (_chooseBots) RecapRow(l.opponents, '${_data.get('bots', 3)}'),
          RecapRow(
            l.difficulty,
            difficultyFromName(_data.get('difficulty', 'medium')).label(l),
          ),
        ],
      ],
    );
  }
}
