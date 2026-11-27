import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../online/api.dart';
import '../../online/ui/create_room_screen.dart';
import '../../online/ui/online_room_screen.dart';
import '../../state/profile_controller.dart';
import '../../state/settings_controller.dart';
import '../../ui/helpers.dart';
import '../../ui/theme/app_theme.dart';
import '../../ui/widgets/avatars.dart';
import '../../ui/widgets/neon.dart';
import '../../ui/widgets/radar.dart';
import '../lan.dart';

/// Stable id of this phone in nearby games (to come back after a drop).
Future<String> _deviceToken() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('nearby.token') ??
      await (() async {
        final t = newPlayerToken();
        await prefs.setString('nearby.token', t);
        return t;
      })();
}

/// Hosts a nearby room with these settings (same body as an online room)
/// and opens it.
Future<void> hostNearbyRoom(
  BuildContext context,
  Map<String, dynamic> body,
) async {
  final profile = context.read<ProfileController>();
  final settings = context.read<SettingsController>();
  final dictionary = await context.loadDictionary();
  final engine = LocalRoomEngine(
    dictionary: dictionary,
    settings: body,
    mode: body['mode'] as String? ?? 'classic',
    onLearn: (cat, w) => settings.learn(dictionary.language, cat, w),
  );
  final host = LanHost(engine, name: profile.pseudo, avatar: profile.avatar);
  try {
    await host.start();
    final (transport, bundle) = await LanTransport.connect(
      host: '127.0.0.1',
      port: host.port,
      name: profile.pseudo,
      avatar: profile.avatar,
      token: await _deviceToken(),
    );
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OnlineRoomScreen(
          bundle: bundle,
          transport: transport,
          nearbyHost: host,
        ),
      ),
    );
  } catch (e) {
    await host.stop();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.errGeneric)));
    }
  }
}

Future<void> joinNearbyRoom(BuildContext context, String host, int port) async {
  final profile = context.read<ProfileController>();
  final l = context.l10n;
  try {
    final (transport, bundle) = await LanTransport.connect(
      host: host,
      port: port,
      name: profile.pseudo,
      avatar: profile.avatar,
      token: await _deviceToken(),
    );
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OnlineRoomScreen(bundle: bundle, transport: transport),
      ),
    );
  } on ApiException catch (e) {
    if (!context.mounted) return;
    final text = switch (e.code) {
      'game_already_started' => l.errGameStarted,
      'room_full' => l.errRoomFull,
      _ => l.onlineError,
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.onlineError)));
    }
  }
}

/// "Duel Room": finds games hosted by phones around (same Wi-Fi or hotspot).
class DuelRoomScreen extends StatefulWidget {
  const DuelRoomScreen({super.key});

  @override
  State<DuelRoomScreen> createState() => _DuelRoomScreenState();
}

class _DuelRoomScreenState extends State<DuelRoomScreen> {
  final _discovery = LanDiscovery();
  StreamSubscription<List<NearbyRoom>>? _sub;
  List<NearbyRoom> _rooms = const [];

  @override
  void initState() {
    super.initState();
    if (lanSupported) {
      _discovery.start().then((_) {
        _sub = _discovery.rooms.listen((r) => setState(() => _rooms = r));
      }, onError: (_) {});
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _discovery.stop();
    super.dispose();
  }

  Future<void> _joinByAddress() async {
    final l = context.l10n;
    final controller = TextEditingController();
    final address = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.joinByIp),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(hintText: l.ipHint),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: Text(l.join),
          ),
        ],
      ),
    );
    final a = address?.trim() ?? '';
    if (a.isEmpty || !mounted) return;
    final parts = a.split(':');
    await joinNearbyRoom(
      context,
      parts.first,
      parts.length > 1 ? int.tryParse(parts[1]) ?? nearbyPort : nearbyPort,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final profile = context.watch<ProfileController>();
    final open = _rooms.where((r) => r.open).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(l.duelRoom),
        actions: [
          IconButton(
            tooltip: l.joinByIp,
            icon: const Icon(Icons.dialpad_rounded),
            onPressed: lanSupported ? _joinByAddress : null,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  RadarRoom(
                    scanning: true,
                    center: l.vs,
                    players: [
                      RadarPlayer(
                        key: 'me',
                        avatar: profile.avatar,
                        name: l.you,
                        frame: AppColors.amber,
                      ),
                      for (final r in open)
                        RadarPlayer(
                          key: r.id,
                          avatar: r.avatar,
                          name: r.name,
                          badge: l.playersCount(r.players, r.maxPlayers),
                          onTap: () => joinNearbyRoom(context, r.host, r.port),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      !lanSupported
                          ? l.nearbyUnsupported
                          : open.isEmpty
                          ? l.nearbySearching
                          : l.tapToJoin,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  GlassCard(
                    child: Row(
                      children: [
                        const Icon3D('mobile_phone', size: 40),
                        const SizedBox(width: 12),
                        Expanded(child: Text(l.nearbyHint)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: NeonButton(
                label: l.hostRoom,
                icon: Icons.add_rounded,
                onPressed: lanSupported
                    ? () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CreateRoomScreen(nearby: true),
                        ),
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
