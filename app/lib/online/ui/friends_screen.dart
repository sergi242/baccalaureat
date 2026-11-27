import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/avatars.dart';
import '../../ui/widgets/neon.dart';
import '../online_session.dart';
import 'online_gate.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  late final OnlineSession session = context.read<OnlineSession>();
  final _code = TextEditingController();
  Map<String, dynamic>? _data;
  StreamSubscription<String>? _events;

  @override
  void initState() {
    super.initState();
    _load();
    _events = session.friendEvents.listen((_) => _load());
  }

  @override
  void dispose() {
    _events?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final d = await session.friends();
      if (mounted) setState(() => _data = d);
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  Future<void> _add() async {
    final code = _code.text.trim();
    if (code.length != 6) return;
    try {
      await session.addFriend(code);
      _code.clear();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.l10n.friendAdded)));
      }
      _load();
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  List<Map<String, dynamic>> _list(String key) =>
      ((_data?[key] as List?) ?? const []).cast<Map<String, dynamic>>();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final me = session.me!;
    return Scaffold(
      appBar: AppBar(title: Text(l.friends)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            GlassCard(
              glow: AppColors.violet,
              onTap: () {
                Clipboard.setData(ClipboardData(text: me.friendCode));
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(l.codeCopied)));
              },
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.myFriendCode,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        GradientText(
                          me.friendCode,
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.copy_rounded, color: AppColors.textMuted),
                ],
              ),
            ),
            SectionTitle(l.addFriend),
            TextField(
              controller: _code,
              maxLength: 6,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                hintText: l.friendCodeHint,
                counterText: '',
                suffixIcon: IconButton(
                  icon: const Icon(
                    Icons.person_add_alt_1_rounded,
                    color: AppColors.cyan,
                  ),
                  onPressed: _add,
                ),
              ),
              onSubmitted: (_) => _add(),
            ),
            if (_data == null)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (_list('incoming').isNotEmpty) ...[
              SectionTitle(l.requests),
              for (final f in _list('incoming'))
                _FriendTile(
                  f: f,
                  trailing: FilledButton(
                    onPressed: () async {
                      await session.acceptFriend(f['id'] as int);
                      _load();
                    },
                    child: Text(l.accept),
                  ),
                ),
            ],
            if (_data != null) ...[
              SectionTitle(l.friends),
              if (_list('friends').isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    l.noFriends,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              for (final f in _list('friends'))
                _FriendTile(
                  f: f,
                  subtitle: l.versus(
                    (f['versus'] as Map)['games'] as int,
                    (f['versus'] as Map)['wins'] as int,
                    (f['versus'] as Map)['losses'] as int,
                  ),
                  trailing: IconButton(
                    tooltip: l.delete,
                    icon: const Icon(Icons.person_remove_outlined),
                    onPressed: () async {
                      await session.removeFriend(f['id'] as int);
                      _load();
                    },
                  ),
                ),
            ],
            if (_list('outgoing').isNotEmpty) ...[
              SectionTitle(l.pendingSent),
              for (final f in _list('outgoing'))
                _FriendTile(
                  f: f,
                  trailing: const Icon(Icons.hourglass_top_rounded),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FriendTile extends StatelessWidget {
  const _FriendTile({required this.f, this.subtitle, this.trailing});

  final Map<String, dynamic> f;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            AvatarBubble(f['avatar'] as String, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NameWithFlag(
                    f['name'] as String,
                    f['country'] as String?,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
