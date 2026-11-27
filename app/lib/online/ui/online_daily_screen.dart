import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/answer_field.dart';
import '../../ui/widgets/avatars.dart';
import '../../ui/widgets/countdown_ring.dart';
import '../../ui/widgets/neon.dart';
import '../online_session.dart';
import 'leaderboard_screen.dart';
import 'online_gate.dart';

/// Ranked daily challenge: the server keeps the time, one try a day.
class OnlineDailyScreen extends StatefulWidget {
  const OnlineDailyScreen({super.key});

  @override
  State<OnlineDailyScreen> createState() => _OnlineDailyScreenState();
}

class _OnlineDailyScreenState extends State<OnlineDailyScreen> {
  late final OnlineSession session = context.read<OnlineSession>();
  Map<String, dynamic>? _daily;
  final Map<String, TextEditingController> _fields = {};
  final Map<String, FocusNode> _focus = {};
  Timer? _timer;
  int _offset = 0;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _load('daily');
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _fields.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _load(String path, {bool post = false, Object? body}) async {
    try {
      final d =
          (post
                  ? await session.api!.post(path, body)
                  : await session.api!.get(path))
              as Map<String, dynamic>;
      _offset =
          (d['server_now'] as int) - DateTime.now().millisecondsSinceEpoch;
      setState(() => _daily = d);
      _timer?.cancel();
      if (_playing) {
        _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
          if (_secondsLeft <= 0) _submit();
          setState(() {});
        });
      }
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Map<String, dynamic>? get _attempt =>
      _daily?['attempt'] as Map<String, dynamic>?;
  bool get _playing => _attempt != null && _attempt!['finished'] != true;
  int get _seconds => _daily?['seconds'] as int? ?? 90;
  int get _secondsLeft {
    final started = _attempt?['started_at'] as int? ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch + _offset;
    return (_seconds - (now - started) / 1000).ceil().clamp(0, _seconds);
  }

  Future<void> _submit() async {
    if (_submitting || !_playing) return;
    _submitting = true;
    _timer?.cancel();
    await _load(
      'daily/submit',
      post: true,
      body: {
        'answers': {for (final e in _fields.entries) e.key: e.value.text},
      },
    );
    _submitting = false;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final d = _daily;
    return Scaffold(
      appBar: AppBar(title: Text(l.onlineDaily)),
      body: d == null
          ? const Center(child: CircularProgressIndicator())
          : _playing
          ? _grid(d)
          : _summary(d),
    );
  }

  Widget _summary(Map<String, dynamic> d) {
    final l = context.l10n;
    final a = _attempt;
    final cats = (d['categories'] as List).cast<Map<String, dynamic>>();
    final results = (d['results'] as Map?)?.cast<String, dynamic>();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(child: Icon3D(a == null ? 'globe' : 'party_popper', size: 96)),
        const SizedBox(height: 8),
        Center(
          child: Container(
            width: 120,
            height: 120,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: const [
                BoxShadow(color: Color(0x33000000), offset: Offset(0, 6)),
              ],
            ),
            child: Text(
              d['letter'] as String,
              style: const TextStyle(
                fontSize: 76,
                fontWeight: FontWeight.w700,
                color: AppColors.bgBottom,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            l.dailyPlayers(d['players'] as int),
            style: const TextStyle(fontSize: 18),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: Text(
            l.dailyRules,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in cats)
              Pill(c['name'] as String, color: Colors.white),
          ],
        ),
        const SizedBox(height: 20),
        if (a != null && a['score'] != null) ...[
          GlassCard(
            gradient: AppColors.warmGradient,
            child: Column(
              children: [
                Text(
                  l.yourScore(a['score'] as int),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (a['rank'] != null)
                  Text(
                    l.yourRank(a['rank'] as int),
                    style: const TextStyle(fontSize: 18),
                  ),
              ],
            ),
          ),
          if (results != null) ...[
            const SizedBox(height: 12),
            for (final c in cats)
              if (results[c['id']] case final Map<String, dynamic> r)
                ListTile(
                  title: Text(c['name'] as String),
                  trailing: Text(
                    '+${r['points']}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: (r['points'] as int) > 0
                          ? AppColors.green
                          : AppColors.textMuted,
                    ),
                  ),
                ),
          ],
          const SizedBox(height: 16),
          NeonButton(
            label: l.seeRanking,
            icon: Icons.leaderboard_rounded,
            gradient: AppColors.coolGradient,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const LeaderboardScreen(initialPeriod: 'daily'),
              ),
            ),
          ),
        ] else
          NeonButton(
            label: l.playNow,
            icon: Icons.play_arrow_rounded,
            onPressed: () => _load('daily/start', post: true),
          ),
      ],
    );
  }

  Widget _grid(Map<String, dynamic> d) {
    final l = context.l10n;
    final cats = (d['categories'] as List).cast<Map<String, dynamic>>();
    final letter = d['letter'] as String;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              LetterBadge(letter),
              const Spacer(),
              CountdownRing(
                secondsLeft: _secondsLeft,
                totalSeconds: _seconds,
                size: 58,
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            itemCount: cats.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final id = cats[i]['id'] as String;
              return AnswerField(
                label: cats[i]['name'] as String,
                letter: letter,
                controller: _fields.putIfAbsent(id, TextEditingController.new),
                focusNode: _focus.putIfAbsent(id, FocusNode.new),
                isLast: i == cats.length - 1,
                onChanged: (_) => setState(() {}),
                onSubmitted: () {
                  if (i < cats.length - 1) {
                    _focus[cats[i + 1]['id']]?.requestFocus();
                  }
                },
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: NeonButton(
            label: l.send,
            icon: Icons.send_rounded,
            gradient: AppColors.redGradient,
            onPressed: _submitting ? null : _submit,
          ),
        ),
      ],
    );
  }
}
