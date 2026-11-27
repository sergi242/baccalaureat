import 'dart:async';
import 'dart:math';

import '../data/dictionary.dart';
import '../game/scoring.dart';
import '../models/round_result.dart';
import '../online/api.dart' show ApiException;

/// Referee of a nearby game, running on the host phone. Same rules and
/// same snapshot format as the online server (backend RoomService), so the
/// room screen works unchanged.
class LocalRoomEngine {
  LocalRoomEngine({
    required this.dictionary,
    required Map<String, dynamic> settings,
    this.mode = 'classic',
    this.onLearn,
    Random? random,
    DateTime Function()? clock,
  }) : settings = normalizeSettings(settings),
       _random = random ?? Random(),
       _clock = clock ?? DateTime.now;

  static const drawSeconds = 4;
  static const graceSeconds = 5;
  static const hardLetters = ['K', 'Q', 'W', 'X', 'Y', 'Z'];

  final Dictionary dictionary;
  Map<String, dynamic> settings;
  String mode;
  final void Function(String category, String word)? onLearn;
  final Random _random;
  final DateTime Function() _clock;

  /// Called after every change with an event name and extra data.
  void Function(String name, Map<String, dynamic> extra)? onEvent;

  String status = 'waiting';
  int hostId = 0;
  final List<_Player> _players = [];
  final List<_Round> _rounds = [];
  final List<Map<String, dynamic>> _messages = [];
  final List<String> _used = [];
  int _nextAnswerId = 1;
  int _nextMessageId = 1;
  Timer? _timer;

  int get _now => _clock().millisecondsSinceEpoch;

  static Map<String, dynamic> normalizeSettings(Map<String, dynamic> s) {
    final custom = <String>[
      for (final n in (s['custom_categories'] as List? ?? const []))
        if ('$n'.trim().isNotEmpty) '$n'.trim(),
    ];
    final ids = <String>{
      ...((s['category_ids'] as List?)?.cast<String>() ?? defaultCategoryIds),
      for (final n in custom) 'custom:$n',
    }.toList();
    return {
      'category_ids': ids,
      'custom_categories': custom,
      'round_seconds': s['round_seconds'] as int? ?? 90,
      'rounds': s['rounds'] as int? ?? 5,
      'full_alphabet': s['full_alphabet'] as bool? ?? false,
      'exclude_hard': s['exclude_hard'] as bool? ?? true,
      'max_players': s['max_players'] as int? ?? 8,
    };
  }

  List<String> get categoryIds =>
      (settings['category_ids'] as List).cast<String>();
  bool get fullAlphabet => settings['full_alphabet'] as bool;

  List<String> get letterPool {
    final all = [for (var c = 65; c <= 90; c++) String.fromCharCode(c)];
    if (fullAlphabet || !(settings['exclude_hard'] as bool)) return all;
    return all.where((l) => !hardLetters.contains(l)).toList();
  }

  int get totalRounds =>
      fullAlphabet ? letterPool.length : settings['rounds'] as int;
  List<_Player> get _active => _players.where((p) => p.active).toList();
  _Round? get _round => _rounds.isEmpty ? null : _rounds.last;

  Never _fail(int status, String code) => throw ApiException(status, code);

  // ---------------------------------------------------------------- lobby

  /// Adds a player (or brings back one who dropped). Returns its id.
  int join(String name, String avatar, String token) {
    final existing = _players.where((p) => p.token == token).firstOrNull;
    if (existing != null) {
      existing
        ..active = true
        ..name = name
        ..avatar = avatar;
      _emit('player.joined', {'user': existing.card});
      return existing.id;
    }
    if (status != 'waiting') _fail(409, 'game_already_started');
    if (_active.length >= (settings['max_players'] as int)) {
      _fail(409, 'room_full');
    }
    final p = _Player(_players.length + 1, name, avatar, token);
    _players.add(p);
    if (hostId == 0) hostId = p.id;
    _emit('player.joined', {'user': p.card});
    return p.id;
  }

  void leave(int id) {
    final p = _player(id);
    if (p == null || !p.active) return;
    p.active = false;
    final active = _active;
    if (hostId == id && active.isNotEmpty) hostId = active.first.id;
    if (active.isEmpty) {
      status = 'finished';
      _timer?.cancel();
      return;
    }
    _emit('player.left', {'user': p.card});
    if (status == 'playing') {
      if (active.length < 2) {
        _finish();
      } else if (_round?.status == 'collecting') {
        _finalizeIfComplete();
      }
    }
  }

  void updateSettings(int by, Map<String, dynamic> body) {
    if (by != hostId) _fail(403, 'host_only');
    if (status != 'waiting') _fail(409, 'game_already_started');
    mode = body['mode'] as String? ?? mode;
    settings = normalizeSettings({...settings, ...body});
    _emit('room.updated');
  }

  void start(int by) {
    if (by != hostId) _fail(403, 'host_only');
    if (status != 'waiting') _fail(409, 'game_already_started');
    if (_active.length < 2) _fail(422, 'need_two_players');
    if (mode == 'teams') {
      final players = [..._active]..shuffle(_random);
      for (var i = 0; i < players.length; i++) {
        players[i].team = i % 2 + 1;
      }
    }
    status = 'playing';
    _newRound();
  }

  // --------------------------------------------------------------- rounds

  void _newRound() {
    var pool = letterPool.where((l) => !_used.contains(l)).toList();
    if (pool.isEmpty) pool = letterPool;
    final letter = pool[_random.nextInt(pool.length)];
    _used.add(letter);
    final starts = _now + drawSeconds * 1000;
    final round = _Round(
      _rounds.length + 1,
      letter,
      starts,
      starts + (settings['round_seconds'] as int) * 1000,
    );
    _rounds.add(round);
    _schedule(round.endsAt + graceSeconds * 1000 + 200);
    _emit('round.started');
  }

  _Round _playing() {
    final r = _round;
    if (status != 'playing' || r == null) _fail(409, 'no_round');
    return r;
  }

  void stop(int by, Map<String, dynamic> answers) {
    final r = _playing();
    if (r.status != 'playing') _fail(409, 'round_not_playing');
    if (_now < r.startsAt) _fail(409, 'round_not_started');
    for (final c in categoryIds) {
      if ('${answers[c] ?? ''}'.trim().isEmpty) _fail(422, 'grid_not_full');
    }
    _save(r, by, answers);
    r
      ..status = 'collecting'
      ..stoppedBy = by
      ..collectUntil = _now + graceSeconds * 1000;
    _schedule(r.collectUntil! + 200);
    _emit('round.stopped', {'by': _player(by)?.card});
    _finalizeIfComplete();
  }

  void submit(int by, Map<String, dynamic> answers) {
    final r = _playing();
    if (r.status == 'review') return;
    if (r.status == 'playing') {
      if (_now < r.endsAt - 2000) _fail(409, 'round_still_running');
      r
        ..status = 'collecting'
        ..collectUntil = max(r.endsAt, _now) + graceSeconds * 1000;
      _schedule(r.collectUntil! + 200);
    }
    _save(r, by, answers);
    _finalizeIfComplete();
  }

  void _save(_Round r, int by, Map<String, dynamic> answers) {
    if (r.submitted.contains(by)) return;
    r.raw[by] = {
      for (final c in categoryIds) c: '${answers[c] ?? ''}'.trim().characters80,
    };
    r.submitted.add(by);
  }

  void _finalizeIfComplete() {
    final r = _round!;
    if (_active.every((p) => r.submitted.contains(p.id))) _finalize(r);
  }

  /// Closes a late round (timer).
  void sync() {
    final r = _round;
    if (status != 'playing' || r == null) return;
    final late = switch (r.status) {
      'playing' => _now > r.endsAt + graceSeconds * 1000,
      'collecting' => _now > r.collectUntil!,
      _ => false,
    };
    if (late) _finalize(r);
  }

  void _schedule(int atMs) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: max(0, atMs - _now)), sync);
  }

  void _finalize(_Round r) {
    if (r.status == 'review') return;
    r.status = 'review';
    _timer?.cancel();
    _rescore(r);
    _emit('round.scored');
  }

  void _rescore(_Round r) {
    final ids = {...r.raw.keys, for (final p in _active) p.id};
    final answers = {
      for (final id in ids)
        '$id': {for (final c in categoryIds) c: r.raw[id]?[c] ?? ''},
    };
    final contested = {
      for (final id in ids)
        '$id': {
          for (final c in categoryIds)
            if (r.result(id, c)?.contest == 'accepted') c,
        },
    };
    final scored = scoreRound(
      answers: answers,
      letter: r.letter,
      categoryIds: categoryIds,
      dictionary: dictionary,
      contested: contested,
    );
    for (final id in ids) {
      for (final c in categoryIds) {
        final s = scored['$id']![c]!;
        final a = r.results
            .putIfAbsent(id, () => {})
            .putIfAbsent(c, () => _Answer(_nextAnswerId++, id, c));
        a
          ..value = answers['$id']![c]!
          ..status = _statusName(s.status)
          ..points = s.points
          ..corrected = s.corrected;
      }
    }
    for (final p in _players) {
      p.score = _rounds.fold(0, (sum, round) => sum + round.pointsOf(p.id));
    }
  }

  static String _statusName(AnswerStatus s) => switch (s) {
    AnswerStatus.unique => 'unique',
    AnswerStatus.shared => 'shared',
    AnswerStatus.empty => 'empty',
    AnswerStatus.wrongLetter => 'wrong_letter',
    AnswerStatus.unknown => 'unknown',
  };

  // ------------------------------------------------------------- contests

  _Answer _answer(int id) {
    final r = _round;
    final a = r?.results.values
        .expand((m) => m.values)
        .where((a) => a.id == id)
        .firstOrNull;
    if (a == null || r!.status != 'review') _fail(409, 'not_in_review');
    return a;
  }

  void contest(int by, int answerId) {
    final a = _answer(answerId);
    if (a.userId != by) _fail(403, 'not_your_answer');
    if (a.status != 'unknown' || a.contest != null) {
      _fail(409, 'not_contestable');
    }
    a.contest = 'open';
    _resolve(a);
    _emit('contest.updated', {'answer_id': a.id});
  }

  void vote(int by, int answerId, bool accept) {
    final a = _answer(answerId);
    if (_player(by)?.active != true) _fail(403, 'not_in_room');
    if (a.userId == by) _fail(403, 'cannot_vote_own_answer');
    if (a.contest != 'open') _fail(409, 'contest_closed');
    a.votes[by] = accept;
    _resolve(a);
    _emit('contest.updated', {'answer_id': a.id});
  }

  void _resolve(_Answer a, {bool closing = false}) {
    final voters = _active.where((p) => p.id != a.userId).length;
    final yes = a.votes.values.where((v) => v).length;
    final no = a.votes.values.where((v) => !v).length;
    final accepted = voters == 0 || yes * 2 > voters;
    final rejected = !accepted && (closing || (voters - no) * 2 <= voters);
    if (accepted) {
      a.contest = 'accepted';
      dictionary.addWord(a.category, a.value);
      onLearn?.call(a.category, a.value);
      _rescore(_round!);
    } else if (rejected) {
      a.contest = 'rejected';
    }
  }

  // ------------------------------------------------------------ game flow

  void next(int by) {
    if (by != hostId) _fail(403, 'host_only');
    final r = _playing();
    if (r.status != 'review') _fail(409, 'round_not_scored');
    for (final a in r.results.values.expand((m) => m.values)) {
      if (a.contest == 'open') _resolve(a, closing: true);
    }
    if (_rounds.length >= totalRounds) {
      _finish();
    } else {
      _newRound();
    }
  }

  void _finish() {
    status = 'finished';
    _timer?.cancel();
    _emit('game.finished');
  }

  Map<String, dynamic> message(int by, String body) {
    if (_player(by)?.active != true) _fail(403, 'not_in_room');
    final m = {
      'id': _nextMessageId++,
      'user_id': by,
      'body': body.trim(),
      'at': _now,
    };
    _messages.add(m);
    onEvent?.call('chat.message', {'message': m});
    return m;
  }

  List<Map<String, dynamic>> get messages => _messages.length > 30
      ? _messages.sublist(_messages.length - 30)
      : List.of(_messages);

  void dispose() => _timer?.cancel();

  // --------------------------------------------------------------- output

  _Player? _player(int id) => _players.where((p) => p.id == id).firstOrNull;

  void _emit(String name, [Map<String, dynamic> extra = const {}]) =>
      onEvent?.call(name, {...extra, 'room': snapshot()});

  List<Map<String, dynamic>> ranking() {
    if (mode == 'teams') {
      final teamScores = <int, int>{};
      for (final p in _players) {
        teamScores[p.team ?? 0] = (teamScores[p.team ?? 0] ?? 0) + p.score;
      }
      final ordered = teamScores.values.toSet().toList()..sort((a, b) => b - a);
      return [
        for (final p in _players)
          {
            'user_id': p.id,
            'score': teamScores[p.team ?? 0],
            'rank': ordered.indexOf(teamScores[p.team ?? 0]!) + 1,
            'team': p.team,
          },
      ]..sort((a, b) => (a['rank'] as int) - (b['rank'] as int));
    }
    final sorted = [..._players]..sort((a, b) => b.score - a.score);
    final out = <Map<String, dynamic>>[];
    for (var i = 0; i < sorted.length; i++) {
      final rank = i > 0 && sorted[i].score == sorted[i - 1].score
          ? out[i - 1]['rank']
          : i + 1;
      out.add({
        'user_id': sorted[i].id,
        'score': sorted[i].score,
        'rank': rank,
        'team': null,
      });
    }
    return out;
  }

  Map<String, dynamic> snapshot() {
    final r = _round;
    return {
      'code': 'LOCAL',
      'status': status,
      'visibility': 'nearby',
      'mode': mode,
      'language': dictionary.language,
      'host_id': hostId,
      'settings': settings,
      'categories': [
        for (final id in categoryIds)
          {
            'id': id,
            'name': dictionary.nameOf(id) ?? id.replaceFirst('custom:', ''),
            'custom': id.startsWith('custom:'),
          },
      ],
      'current_round': _rounds.length,
      'total_rounds': totalRounds,
      'players': [
        for (final p in _players)
          {...p.card, 'team': p.team, 'score': p.score, 'active': p.active},
      ],
      'teams': mode == 'teams'
          ? [
              for (final t in [1, 2])
                {
                  'team': t,
                  'score': _players
                      .where((p) => p.team == t)
                      .fold(0, (s, p) => s + p.score),
                },
            ]
          : null,
      'round': r == null
          ? null
          : {
              'number': r.number,
              'letter': r.letter,
              'status': r.status,
              'starts_at': r.startsAt,
              'ends_at': r.endsAt,
              'collect_until': r.collectUntil,
              'stopped_by': r.stoppedBy,
              'submitted': r.submitted.toList(),
            },
      'results': r == null || r.status != 'review'
          ? null
          : {
              'round': r.number,
              'letter': r.letter,
              'answers': {
                for (final e in r.results.entries)
                  '${e.key}': {
                    for (final a in e.value.entries) a.key: a.value.toJson(),
                  },
              },
            },
      'ranking': status == 'finished' ? ranking() : null,
      'server_now': _now,
    };
  }
}

class _Player {
  _Player(this.id, this.name, this.avatar, this.token);
  final int id;
  String name;
  String avatar;
  final String token;
  int? team;
  int score = 0;
  bool active = true;

  Map<String, dynamic> get card => {
    'id': id,
    'name': name,
    'avatar': avatar,
    'country': null,
    'level': 1,
  };
}

class _Round {
  _Round(this.number, this.letter, this.startsAt, this.endsAt);
  final int number;
  final String letter;
  final int startsAt;
  final int endsAt;
  String status = 'playing';
  int? collectUntil;
  int? stoppedBy;
  final Set<int> submitted = {};
  final Map<int, Map<String, String>> raw = {};
  final Map<int, Map<String, _Answer>> results = {};

  _Answer? result(int user, String category) => results[user]?[category];
  int pointsOf(int user) => (results[user]?.values ?? const <_Answer>[]).fold(
    0,
    (s, a) => s + a.points,
  );
}

class _Answer {
  _Answer(this.id, this.userId, this.category);
  final int id;
  final int userId;
  final String category;
  String value = '';
  String status = 'empty';
  int points = 0;
  String? corrected;
  String? contest;
  final Map<int, bool> votes = {};

  Map<String, dynamic> toJson() => {
    'id': id,
    'value': value,
    'status': status,
    'points': points,
    'corrected': corrected,
    'contest': contest,
    'yes': votes.values.where((v) => v).length,
    'no': votes.values.where((v) => !v).length,
  };
}

extension on String {
  /// At most 80 characters, like the server.
  String get characters80 => length > 80 ? substring(0, 80) : this;
}
