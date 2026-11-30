import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/avatars.dart';
import '../../ui/widgets/neon.dart';
import '../../ui/widgets/states.dart';
import '../direct_messages.dart';
import '../models.dart';
import '../online_session.dart';
import 'chat_screen.dart';

/// Opens the chat full screen (no bottom bar: the keyboard is coming).
Future<void> openChat(BuildContext context, OnlineUser user) => Navigator.of(
  context,
  rootNavigator: true,
).push(MaterialPageRoute<void>(builder: (_) => ChatScreen(user: user)));

/// Conversations with friends, newest first.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  late final OnlineSession session = context.read<OnlineSession>();
  List<Conversation>? _items;
  bool _error = false;
  StreamSubscription<(DirectMessage, OnlineUser)>? _sub;

  @override
  void initState() {
    super.initState();
    _load();
    _sub = session.directMessages.listen((_) => _load());
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final items = await session.conversations();
      if (mounted) {
        setState(() {
          _items = items;
          _error = false;
        });
      }
    } catch (_) {
      if (mounted && _items == null) setState(() => _error = true);
    }
  }

  Future<void> _newMessage() async {
    final friend = await Navigator.of(context).push<OnlineUser>(
      MaterialPageRoute<OnlineUser>(builder: (_) => const FriendPicker()),
    );
    if (friend == null || !mounted) return;
    await openChat(context, friend);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.messages)),
      floatingActionButton: (_items?.isNotEmpty ?? false)
          ? FloatingActionButton.extended(
              onPressed: _newMessage,
              icon: const Icon(Icons.edit_rounded),
              label: Text(l.newMessage),
            )
          : null,
      body: SafeArea(child: _body(l)),
    );
  }

  Widget _body(dynamic l) {
    final items = _items;
    if (_error) {
      return EmptyState(
        icon: 'globe',
        title: l.onlineError,
        actionLabel: l.retry,
        onAction: _load,
      );
    }
    if (items == null) return LoadingView(message: l.loading);
    if (items.isEmpty) {
      return EmptyState(
        icon: 'heart',
        title: l.noConversations,
        message: l.noConversationsHint,
        actionLabel: l.newMessage,
        onAction: _newMessage,
      );
    }
    final locale = Localizations.localeOf(context).toLanguageTag();
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final c = items[i];
          final preview = c.last.hasAudio
              ? '🎤 ${l.voiceMessage}'
              : (c.last.body ?? '');
          final at = c.last.at;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              onTap: () async {
                await openChat(context, c.user);
                _load();
              },
              child: Row(
                children: [
                  AvatarBubble(c.user.avatar, size: 50),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: c.unread > 0
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: c.unread > 0
                                ? Colors.white
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (at != null)
                        Text(
                          DateFormat.Hm(locale).format(at),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      if (c.unread > 0)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${c.unread}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Finds a player by nickname (or picks a friend) to start a conversation.
/// Pops the chosen [OnlineUser].
class FriendPicker extends StatefulWidget {
  const FriendPicker({super.key});

  @override
  State<FriendPicker> createState() => _FriendPickerState();
}

class _FriendPickerState extends State<FriendPicker> {
  late final OnlineSession session = context.read<OnlineSession>();
  final _search = TextEditingController();
  Timer? _debounce;
  List<OnlineUser>? _friends;
  List<OnlineUser>? _found;
  bool _searching = false;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _loadFriends();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadFriends() async {
    try {
      final j = await session.friends();
      final list = ((j['friends'] as List?) ?? const [])
          .map((e) => OnlineUser.fromJson(e as Map<String, dynamic>))
          .toList();
      if (mounted) setState(() => _friends = list);
    } catch (_) {
      if (mounted) setState(() => _error = true);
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
      } catch (_) {
        if (mounted) setState(() => _searching = false);
      }
    });
  }

  Widget _tile(OnlineUser u) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: () => Navigator.of(context).pop(u),
      child: Row(
        children: [
          AvatarBubble(u.avatar, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: NameWithFlag(
              u.name,
              u.country,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          const Icon(Icons.chat_bubble_rounded, color: AppColors.cyan),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final searching = _search.text.trim().length >= 2;
    Widget list;
    if (_error && !searching) {
      list = EmptyState(
        icon: 'globe',
        title: l.onlineError,
        actionLabel: l.retry,
        onAction: () {
          setState(() => _error = false);
          _loadFriends();
        },
      );
    } else if (searching) {
      final found = _found;
      if (_searching && found == null) {
        list = LoadingView(message: l.loading);
      } else if (found == null || found.isEmpty) {
        list = EmptyState(icon: 'heart', title: l.noPlayerFound);
      } else {
        list = ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [for (final u in found) _tile(u)],
        );
      }
    } else if (_friends == null) {
      list = LoadingView(message: l.loading);
    } else if (_friends!.isEmpty) {
      list = EmptyState(
        icon: 'heart',
        title: l.searchPlayer,
        message: l.searchPlayerHint,
      );
    } else {
      list = ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SectionTitle(l.yourFriends),
          for (final f in _friends!) _tile(f),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l.newMessage)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _search,
                autofocus: true,
                onChanged: (v) {
                  setState(() {});
                  _onSearch(v);
                },
                decoration: InputDecoration(
                  hintText: l.searchPlayerHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(child: list),
          ],
        ),
      ),
    );
  }
}
