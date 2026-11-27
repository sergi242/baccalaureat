import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/dictionary.dart';
import '../../models/category.dart';
import '../../models/game_mode.dart';
import '../../state/settings_controller.dart';
import '../game_launcher.dart';
import '../helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/neon.dart';
import 'game_screen.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key, required this.mode});

  final GameMode mode;

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late final SettingsController _settings = context.read<SettingsController>();
  late final Future<Dictionary> _dictionary = context.loadDictionary();

  late final Set<String> _selected = {..._settings.selectedCategories};
  late List<String> _custom = [..._settings.customCategories];
  late int _seconds = const [60, 90, 120, 180].contains(_settings.roundSeconds)
      ? _settings.roundSeconds
      : 90;
  late int _rounds = const [3, 5, 7, 10].contains(_settings.rounds)
      ? _settings.rounds
      : 5;
  late int _bots = switch (widget.mode) {
    GameMode.duel => 1,
    GameMode.battleRoyale => 5,
    GameMode.survival => 0,
    _ => _settings.botCount.clamp(1, 5),
  };
  late BotDifficulty _difficulty = difficultyFromName(_settings.difficulty);
  late bool _excludeHard = _settings.excludeHardLetters;
  bool _fullAlphabet = false;

  bool get _hasRounds =>
      widget.mode == GameMode.classic || widget.mode == GameMode.duel;
  bool get _hasBots => widget.mode != GameMode.survival;

  Future<void> _addCustom() async {
    final l = context.l10n;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.addCategory),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              maxLength: 28,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l.customCategoryHint),
              onSubmitted: (v) => Navigator.pop(ctx, v),
            ),
            Text(
              l.customCategoryNote,
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(l.add),
          ),
        ],
      ),
    );
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty || _custom.contains(trimmed)) return;
    setState(() {
      _custom = [..._custom, trimmed];
      _selected.add(Category.customId(trimmed));
    });
  }

  void _start(Dictionary dictionary) {
    final ordered = [
      for (final c in dictionary.categories)
        if (_selected.contains(c.id)) c.id,
      for (final name in _custom)
        if (_selected.contains(Category.customId(name)))
          Category.customId(name),
    ];
    _settings.update((s) {
      s.selectedCategories = ordered;
      s.customCategories = _custom;
      s.roundSeconds = _seconds;
      if (_hasRounds) s.rounds = _rounds;
      if (widget.mode == GameMode.classic) s.botCount = _bots;
      s.difficulty = _difficulty.name;
      s.excludeHardLetters = _excludeHard;
    });
    final config = GameConfig(
      mode: widget.mode,
      categoryIds: ordered,
      roundSeconds: _seconds,
      rounds: _hasRounds && _fullAlphabet ? allLetters.length : _rounds,
      botCount: _hasBots ? _bots : 0,
      difficulty: _difficulty,
      letters: _hasRounds && _fullAlphabet ? allLetters : _settings.letters,
      fullAlphabet: _hasRounds && _fullAlphabet,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => GameScreen(config: config, dictionary: dictionary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(widget.mode.title(l))),
      body: FutureBuilder<Dictionary>(
        future: _dictionary,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final dictionary = snap.data!;
          final categories = [
            ...dictionary.categories,
            for (final name in _custom)
              Category(id: Category.customId(name), name: name, custom: true),
          ];
          final selectedCount = categories
              .where((c) => _selected.contains(c.id))
              .length;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    GlassCard(
                      glow: widget.mode.gradient.colors.first,
                      child: Row(
                        children: [
                          Icon(
                            widget.mode.icon,
                            color: widget.mode.gradient.colors.last,
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Text(widget.mode.description(l))),
                        ],
                      ),
                    ),
                    SectionTitle(
                      l.categories,
                      trailing: Pill(
                        l.categoriesCount(selectedCount),
                        color: selectedCount >= 3
                            ? AppColors.cyan
                            : AppColors.red,
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in categories)
                          c.custom
                              ? InputChip(
                                  label: Text(c.name),
                                  selected: _selected.contains(c.id),
                                  avatar: const Icon(
                                    Icons.edit_rounded,
                                    size: 16,
                                  ),
                                  onSelected: (v) => setState(
                                    () => v
                                        ? _selected.add(c.id)
                                        : _selected.remove(c.id),
                                  ),
                                  onDeleted: () => setState(() {
                                    _custom = [..._custom]..remove(c.name);
                                    _selected.remove(c.id);
                                  }),
                                )
                              : FilterChip(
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
                          onPressed: _addCustom,
                        ),
                      ],
                    ),
                    SectionTitle(l.timer),
                    _Choices<int>(
                      values: const [60, 90, 120, 180],
                      selected: _seconds,
                      label: (v) => l.seconds(v),
                      onChanged: (v) => setState(() => _seconds = v),
                    ),
                    if (_hasRounds) ...[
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
                        _Choices<int>(
                          values: const [3, 5, 7, 10],
                          selected: _rounds,
                          label: (v) => '$v',
                          onChanged: (v) => setState(() => _rounds = v),
                        ),
                    ],
                    if (widget.mode == GameMode.classic ||
                        widget.mode == GameMode.battleRoyale) ...[
                      SectionTitle(l.opponents),
                      _Choices<int>(
                        values: widget.mode == GameMode.classic
                            ? const [1, 2, 3, 4, 5]
                            : const [3, 4, 5, 6, 7],
                        selected: _bots,
                        label: (v) => '$v',
                        onChanged: (v) => setState(() => _bots = v),
                      ),
                    ],
                    if (_hasBots) ...[
                      SectionTitle(l.difficulty),
                      _Choices<BotDifficulty>(
                        values: BotDifficulty.values,
                        selected: _difficulty,
                        label: (v) => v.label(l),
                        onChanged: (v) => setState(() => _difficulty = v),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (!(_hasRounds && _fullAlphabet))
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l.hardLetters),
                        value: _excludeHard,
                        onChanged: (v) => setState(() => _excludeHard = v),
                      ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (selectedCount < 3)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            l.minCategories,
                            style: const TextStyle(color: AppColors.red),
                          ),
                        ),
                      NeonButton(
                        label: l.startGame,
                        icon: Icons.play_arrow_rounded,
                        gradient: widget.mode.gradient,
                        onPressed: selectedCount >= 3
                            ? () => _start(dictionary)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
  });

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final v in values)
          ChoiceChip(
            label: Text(label(v)),
            selected: v == selected,
            showCheckmark: false,
            onSelected: (_) => onChanged(v),
          ),
      ],
    );
  }
}
