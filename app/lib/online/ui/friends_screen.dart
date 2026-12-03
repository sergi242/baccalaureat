import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/avatars.dart';
import '../../ui/widgets/neon.dart';
import '../online_session.dart';
import '../models.dart';
import '../../ui/widgets/states.dart';
import 'messages_screen.dart';
import 'online_gate.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key, this.embedded = false});

  /// Inside a tab: the body only, no app bar.
  final bool embedded;

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

/// The friends menu: friends, requests, and a way to add people (by
/// nickname or by friend code), one section at a time.
class _FriendsScreenState extends State<FriendsScreen> {
  late final OnlineSession session = context.read<OnlineSession>();
  final _code = TextEditingController();
  final _search = TextEditingController();
  Map<String, dynamic>? _data;
  bool _error = false;
  int _pane = 0;
  StreamSubscription<String>? _events;
  Timer? _debounce;
  List<OnlineUser>? _found;
  bool _searching = false;
  final _requested = <int>{};

  @override
  void initState() {
    super.initState();
    _load();
    _events = session.friendEvents.listen((_) => _load());
  }

  @override
  void dispose() {
    _events?.cancel();
    _debounce?.cancel();
    _code.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final d = await session.friends();
      if (mounted) {
        setState(() {
          _data = d;
          _error = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = true);
        showError(context, e);
      }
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

  void _onSearch(String text) {
    _debounce?.cancel();
    if (text.trim().length < 2) {
      setState(() {
        _found = null;
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final users = await session.searchUsers(text);
        if (mounted && _search.text == text) {
          setState(() {
            _found = users;
            _searching = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => _searching = false);
          showError(context, e);
        }
      }
    });
  }

  Future<void> _request(OnlineUser u) async {
    try {
      await session.addFriendById(u.id);
      if (mounted) setState(() => _requested.add(u.id));
      _load();
    } catch (e) {
      if (mounted) showError(context, e);
    }
  }

  List<Map<String, dynamic>> _list(String key) =>
      ((_data?[key] as List?) ?? const []).cast<Map<String, dynamic>>();

  OnlineUser _user(Map<String, dynamic> f) => OnlineUser.fromJson(f);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final incoming = _list('incoming');
    final body = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: PillTabs(
            labels: [
              l.friends,
              incoming.isEmpty
                  ? l.tabRequests
                  : '${l.tabRequests} (${incoming.length})',
              l.tabAdd,
            ],
            index: _pane,
            onChanged: (i) => setState(() => _pane = i),
          ),
        ),
        Expanded(child: _pane == 2 ? _addPane(l) : _listPane(l)),
      ],
    );
    return widget.embedded
        ? body
        : Scaffold(
            appBar: AppBar(title: Text(l.friends)),
            body: SafeArea(child: body),
          );
  }

  Widget _listPane(dynamic l) {
    if (_error && _data == null) {
      return EmptyState(
        icon: 'globe',
        title: l.onlineError,
        actionLabel: l.retry,
        onAction: _load,
      );
    }
    if (_data == null) return LoadingView(message: l.loading);
    if (_pane == 1) return _requestsPane(l);
    final friends = _list('friends');
    if (friends.isEmpty) {
      return EmptyState(
        icon: 'heart',
        title: l.noFriends,
        actionLabel: l.addFriend,
        onAction: () => setState(() => _pane = 2),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 48),
        itemCount: friends.length,
        itemBuilder: (context, i) {
          final f = friends[i];
          final versus = f['versus'] as Map;
          return _FriendTile(
            f: f,
            subtitle: l.versus(
              versus['games'] as int,
              versus['wins'] as int,
              versus['losses'] as int,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l.writeTo,
                  iconSize: 28,
                  icon: const Icon(
                    Icons.chat_bubble_rounded,
                    color: AppColors.cyan,
                  ),
                  onPressed: () => openChat(context, _user(f)),
                ),
                IconButton(
                  tooltip: l.delete,
                  icon: const Icon(Icons.person_remove_outlined),
                  onPressed: () async {
                    await session.removeFriend(f['id'] as int);
                    _load();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _requestsPane(dynamic l) {
    final incoming = _list('incoming');
    final outgoing = _list('outgoing');
    if (incoming.isEmpty && outgoing.isEmpty) {
      return EmptyState(icon: 'heart', title: l.noRequests);
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 48),
      children: [
        for (final f in incoming)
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
        if (outgoing.isNotEmpty) SectionTitle(l.pendingSent),
        for (final f in outgoing)
          _FriendTile(f: f, trailing: const Icon(Icons.hourglass_top_rounded)),
      ],
    );
  }

  Widget _addPane(dynamic l) {
    final me = session.me!;
    final friendIds = {for (final f in _list('friends')) f['id'] as int};
    final found = _found;
    Widget results;
    if (_searching) {
      results = const Center(child: CircularProgressIndicator());
    } else if (found != null && found.isEmpty) {
      results = Center(child: Text(l.noPlayerFound));
    } else if (found != null) {
      // Players found: a list, it scrolls.
      results = ListView(
        padding: const EdgeInsets.only(top: 4, bottom: 24),
        children: [
          for (final u in found)
            _FriendTile(
              f: {
                'id': u.id,
                'name': u.name,
                'avatar': u.avatar,
                'country': u.country,
              },
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: l.writeTo,
                    iconSize: 28,
                    icon: const Icon(
                      Icons.chat_bubble_rounded,
                      color: AppColors.cyan,
                    ),
                    onPressed: () => openChat(context, u),
                  ),
                  if (friendIds.contains(u.id))
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.green,
                    )
                  else if (_requested.contains(u.id))
                    const Icon(Icons.hourglass_top_rounded)
                  else
                    IconButton(
                      tooltip: l.sendRequest,
                      iconSize: 28,
                      icon: const Icon(
                        Icons.person_add_alt_1_rounded,
                        color: AppColors.amber,
                      ),
                      onPressed: () => _request(u),
                    ),
                ],
              ),
            ),
        ],
      );
    } else {
      // Nothing searched yet: the friend code, to share or to enter.
      results = SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 8),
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
            const SizedBox(height: 12),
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
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(
        children: [
          TextField(
            controller: _search,
            onChanged: _onSearch,
            decoration: InputDecoration(
              hintText: l.searchPlayerHint,
              prefixIcon: const Icon(Icons.search_rounded),
            ),
          ),
          Expanded(child: results),
        ],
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
