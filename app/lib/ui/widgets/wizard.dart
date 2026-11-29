import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers.dart';
import '../theme/app_theme.dart';
import 'neon.dart';
import 'states.dart';

/// The answers of a wizard, saved on the phone after every change: closing
/// the app (or a phone call) never loses the progress.
class WizardData extends ChangeNotifier {
  WizardData(this.key, {Map<String, dynamic> defaults = const {}})
    : _values = {...defaults};

  final String key;
  final Map<String, dynamic> _values;
  int step = 0;
  bool loaded = false;

  /// True when saved progress was found (a step later than the first, or
  /// answers different from the defaults).
  bool resumed = false;
  Timer? _saveTimer;

  String get _prefsKey => 'wizard.$key';

  T get<T>(String name, T fallback) {
    final v = _values[name];
    return v is T ? v : fallback;
  }

  List<String> getList(String name) =>
      ((_values[name] as List?) ?? const []).cast<String>();

  void set(String name, Object? value) {
    _values[name] = value;
    notifyListeners();
    _scheduleSave();
  }

  void goTo(int next) {
    step = next;
    notifyListeners();
    _scheduleSave();
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw != null) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        _values.addAll((j['values'] as Map).cast<String, dynamic>());
        step = j['step'] as int? ?? 0;
        resumed = step > 0;
      }
    } catch (_) {
      // Corrupt save: start fresh.
    }
    loaded = true;
    notifyListeners();
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 250), save);
  }

  Future<void> save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _prefsKey,
        jsonEncode({'step': step, 'values': _values}),
      );
    } catch (_) {}
  }

  /// The wizard is finished: forget the saved progress.
  Future<void> clear() async {
    _saveTimer?.cancel();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsKey);
    } catch (_) {}
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    super.dispose();
  }
}

class WizardStepDef {
  const WizardStepDef({
    required this.title,
    required this.builder,
    this.subtitle,
    this.valid,
  });

  final String title;
  final String? subtitle;
  final Widget Function(BuildContext context) builder;

  /// Continue stays disabled until this returns true.
  final bool Function()? valid;
}

/// A guided flow: one question per step, a visible progress bar, Back and
/// Continue buttons, and a last step that summarizes before the final
/// action. Put the summary in the last [steps] entry.
class WizardScaffold extends StatefulWidget {
  const WizardScaffold({
    super.key,
    required this.title,
    required this.data,
    required this.steps,
    required this.finishLabel,
    required this.onFinish,
    this.finishGradient = AppColors.greenGradient,
  });

  final String title;
  final WizardData data;
  final List<WizardStepDef> steps;
  final String finishLabel;
  final Gradient finishGradient;

  /// Called on the last step. Return false to stay on the screen (error).
  final Future<bool> Function() onFinish;

  @override
  State<WizardScaffold> createState() => _WizardScaffoldState();
}

class _WizardScaffoldState extends State<WizardScaffold> {
  bool _busy = false;
  int _lastStep = 0;

  @override
  void initState() {
    super.initState();
    if (!widget.data.loaded) widget.data.load();
  }

  int get _step => widget.data.step.clamp(0, widget.steps.length - 1);

  void _go(int next) {
    _lastStep = _step;
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.selectionClick();
    widget.data.goTo(next.clamp(0, widget.steps.length - 1));
  }

  Future<void> _finish() async {
    setState(() => _busy = true);
    final ok = await widget.onFinish();
    if (ok) await widget.data.clear();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(_step - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: widget.data,
            builder: (context, _) {
              if (!widget.data.loaded) {
                return LoadingView(message: l.loading);
              }
              final steps = widget.steps;
              final step = _step;
              final def = steps[step];
              final last = step == steps.length - 1;
              final valid = def.valid?.call() ?? true;
              final forward = step >= _lastStep;
              return Column(
                children: [
                  _TopBar(
                    title: widget.title,
                    step: step,
                    total: steps.length,
                    onClose: () => Navigator.of(context).maybePop(),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      transitionBuilder: (child, anim) => SlideTransition(
                        position: Tween(
                          begin: Offset(forward ? 0.18 : -0.18, 0),
                          end: Offset.zero,
                        ).animate(anim),
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                      child: KeyedSubtree(
                        key: ValueKey(step),
                        child: _StepBody(def: def),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                    child: Row(
                      children: [
                        if (step > 0) ...[
                          Expanded(
                            flex: 2,
                            child: NeonButton(
                              label: l.wizPrevious,
                              gradient: const LinearGradient(
                                colors: [Color(0x66FFFFFF), Color(0x44FFFFFF)],
                              ),
                              height: 56,
                              fontSize: 17,
                              onPressed: _busy ? null : () => _go(step - 1),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          flex: 3,
                          child: NeonButton(
                            label: last ? widget.finishLabel : l.wizContinue,
                            icon: last ? Icons.check_rounded : null,
                            gradient: last
                                ? widget.finishGradient
                                : AppColors.coolGradient,
                            height: 56,
                            fontSize: 18,
                            onPressed: !valid || _busy
                                ? null
                                : last
                                ? _finish
                                : () => _go(step + 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.title,
    required this.step,
    required this.total,
    required this.onClose,
  });

  final String title;
  final int step;
  final int total;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                iconSize: 28,
                icon: const Icon(Icons.close_rounded),
                onPressed: onClose,
              ),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                l.wizStepOf(step + 1, total),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Row(
              children: [
                for (var i = 0; i < total; i++)
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 8,
                      margin: EdgeInsets.only(right: i == total - 1 ? 0 : 6),
                      decoration: BoxDecoration(
                        color: i <= step
                            ? AppColors.amber
                            : Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepBody extends StatelessWidget {
  const _StepBody({required this.def});

  final WizardStepDef def;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            def.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
          if (def.subtitle != null) ...[
            const SizedBox(height: 6),
            Text(def.subtitle!, style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 18),
          def.builder(context),
        ],
      ),
    );
  }
}

/// One line of a summary step: a label and its value.
class RecapRow extends StatelessWidget {
  const RecapRow(this.label, this.value, {super.key, this.icon});

  final String label;
  final String value;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.bodySmall),
            ),
            const SizedBox(width: 12),
            Flexible(
              flex: 2,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
