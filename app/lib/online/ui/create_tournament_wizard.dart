import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/dictionary.dart';
import '../../models/category.dart';
import '../../state/settings_controller.dart';
import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/choice_cards.dart';
import '../../ui/widgets/states.dart';
import '../../ui/widgets/wizard.dart';
import '../online_session.dart';
import 'online_gate.dart';

/// Guided creation of a tournament: name and size, categories, timer,
/// summary. Pops with the created [TournamentState] (the caller opens it
/// inside the tournaments tab).
class CreateTournamentWizard extends StatefulWidget {
  const CreateTournamentWizard({super.key});

  @override
  State<CreateTournamentWizard> createState() => _CreateTournamentWizardState();
}

class _CreateTournamentWizardState extends State<CreateTournamentWizard> {
  late final SettingsController _settings = context.read<SettingsController>();
  late final Future<Dictionary> _dictionary = context.loadDictionary();
  late final WizardData _data = WizardData(
    'tournament',
    defaults: {
      'name': '',
      'size': 8,
      'cats': _settings.selectedCategories
          .where((c) => !c.startsWith('custom:'))
          .toList(),
      'seconds': 60,
    },
  );

  @override
  void dispose() {
    _data.dispose();
    super.dispose();
  }

  Future<bool> _create(Dictionary dictionary) async {
    if (!await ensureOnline(context) || !mounted) return false;
    final session = context.read<OnlineSession>();
    final chosen = _data.getList('cats').toSet();
    final body = {
      'name': _data.get('name', '').trim(),
      'language': context.gameLanguage,
      'category_ids': [
        for (final c in dictionary.categories)
          if (chosen.contains(c.id)) c.id,
      ],
      'round_seconds': _data.get('seconds', 60),
      'max_players': _data.get('size', 8),
    };
    final navigator = Navigator.of(context);
    try {
      final state = await session.createTournament(body);
      navigator.pop(state);
      return true;
    } catch (e) {
      if (mounted) showError(context, e);
      return false;
    }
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
        final all = [
          for (final c in dictionary.categories)
            Category(id: c.id, name: c.name),
        ];
        return WizardScaffold(
          title: l.createTournament,
          data: _data,
          finishLabel: l.create,
          finishGradient: AppColors.warmGradient,
          onFinish: () => _create(dictionary),
          steps: [
            WizardStepDef(
              title: l.wizNameQ,
              subtitle: l.tournamentRules,
              builder: (context) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _NameField(
                    initial: _data.get('name', ''),
                    hint: l.tournamentName,
                    onChanged: (v) => _data.set('name', v),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l.wizSizeQ,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ValueTiles<int>(
                    values: const [4, 8, 12, 16],
                    selected: _data.get('size', 8),
                    label: (v) => '$v',
                    onChanged: (v) => _data.set('size', v),
                  ),
                ],
              ),
            ),
            WizardStepDef(
              title: l.wizCategoriesQ,
              subtitle: l.wizCategoriesHint,
              valid: () => _data.getList('cats').length >= 3,
              builder: (context) => CategoryStepBody(
                all: all,
                selected: _data.getList('cats').toSet(),
                onChanged: (s) => _data.set('cats', s.toList()),
              ),
            ),
            WizardStepDef(
              title: l.wizTimerQ,
              builder: (context) => ValueTiles<int>(
                values: const [45, 60, 90],
                selected: _data.get('seconds', 60),
                label: (v) => l.seconds(v),
                onChanged: (v) => _data.set('seconds', v),
              ),
            ),
            WizardStepDef(
              title: l.wizReadyQ,
              subtitle: l.wizRecapIntro,
              builder: (context) {
                final names = [
                  for (final c in all)
                    if (_data.getList('cats').contains(c.id)) c.name,
                ];
                final name = _data.get('name', '').trim();
                return Column(
                  children: [
                    RecapRow(l.tournamentName, name.isEmpty ? '—' : name),
                    RecapRow(l.maxPlayers, '${_data.get('size', 8)}'),
                    RecapRow(
                      l.categories,
                      '${names.length} · ${names.take(3).join(', ')}${names.length > 3 ? '…' : ''}',
                    ),
                    RecapRow(l.timer, l.seconds(_data.get('seconds', 60))),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _NameField extends StatefulWidget {
  const _NameField({
    required this.initial,
    required this.hint,
    required this.onChanged,
  });

  final String initial;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<_NameField> createState() => _NameFieldState();
}

class _NameFieldState extends State<_NameField> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      maxLength: 40,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      decoration: InputDecoration(
        hintText: widget.hint,
        counterText: '',
        prefixIcon: const Icon(Icons.emoji_events_rounded),
      ),
      onChanged: widget.onChanged,
    );
  }
}
