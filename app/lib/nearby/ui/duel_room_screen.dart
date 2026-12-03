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
  final saved = prefs.getString('nearby.token');
  if (saved != null) return saved;
  final token = newPlayerToken();
  await prefs.setString('nearby.token', token);
  return token;
}

String techLabel(Set<NearbyTech> techs, String wifi, String bluetooth) {
  final names = [
    if (techs.contains(NearbyTech.wifi)) wifi,
    if (techs.contains(NearbyTech.bluetooth)) bluetooth,
  ];
  return names.join(' + ');
}

/// Hosts a nearby room with these settings (same body as an online room),
/// visible on Wi-Fi and/or Bluetooth, and opens it.
Future<bool> hostNearbyRoom(
  BuildContext context,
  Map<String, dynamic> body,
) async {
  final profile = context.read<ProfileController>();
  final settings = context.read<SettingsController>();
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final dictionary = await context.loadDictionary();
  if (!context.mounted) return false;

  var direct = settings.nearbyBluetooth && directSupported;
  if (direct && !await ensureDirectPermissions()) {
    direct = false;
    messenger.showSnackBar(SnackBar(content: Text(l.bluetoothPermission)));
  }
  final engine = LocalRoomEngine(
    dictionary: dictionary,
    settings: body,
    mode: body['mode'] as String? ?? 'classic',
    onLearn: (cat, w) => settings.learn(dictionary.language, cat, w),
  );
  final server = RoomServer(
    engine,
    name: profile.pseudo,
    avatar: profile.avatar,
  );
  try {
    for (final listener in createHostListeners(
      wifi: settings.nearbyWifi,
      direct: direct,
    )) {
      await server.addListener(listener);
    }
    if (server.techs.isEmpty) throw StateError('no_technology');
    if (settings.nearbyBluetooth &&
        directSupported &&
        !server.techs.contains(NearbyTech.bluetooth)) {
      messenger.showSnackBar(SnackBar(content: Text(l.bluetoothFailed)));
    }
    // The host plays like everybody else, through an in-memory pipe.
    final (hostSide, playerSide) = memoryChannelPair();
    server.attach(hostSide);
    final (transport, bundle) = await ChannelTransport.connect(
      playerSide,
      name: profile.pseudo,
      avatar: profile.avatar,
      token: await _deviceToken(),
    );
    if (!context.mounted) {
      await server.stop();
      return false;
    }
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => OnlineRoomScreen(
          bundle: bundle,
          transport: transport,
          nearbyHost: server,
        ),
      ),
    );
    return true;
  } catch (e) {
    await server.stop();
    messenger.showSnackBar(SnackBar(content: Text(l.errGeneric)));
    return false;
  }
}

/// Opens a room found on the radar (any technology) or typed by address.
Future<void> joinNearbyChannel(
  BuildContext context,
  Future<Channel> Function() connect,
) async {
  final profile = context.read<ProfileController>();
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  try {
    final channel = await connect();
    final (transport, bundle) = await ChannelTransport.connect(
      channel,
      name: profile.pseudo,
      avatar: profile.avatar,
      token: await _deviceToken(),
    );
    if (!context.mounted) return;
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => OnlineRoomScreen(bundle: bundle, transport: transport),
      ),
    );
  } on ApiException catch (e) {
    final text = switch (e.code) {
      'game_already_started' => l.errGameStarted,
      'room_full' => l.errRoomFull,
      _ => l.onlineError,
    };
    messenger.showSnackBar(SnackBar(content: Text(text)));
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l.onlineError)));
  }
}

/// "Duel Room": finds games hosted by phones around, over Wi-Fi (everyone)
/// and Bluetooth (Android with Android, iPhone with iPhone).
class DuelRoomScreen extends StatefulWidget {
  const DuelRoomScreen({super.key});

  @override
  State<DuelRoomScreen> createState() => _DuelRoomScreenState();
}

class _DuelRoomScreenState extends State<DuelRoomScreen> {
  MergedDiscovery? _discovery;
  StreamSubscription<List<DiscoveredRoom>>? _sub;
  List<DiscoveredRoom> _rooms = const [];
  bool _bluetoothFailed = false;

  @override
  void initState() {
    super.initState();
    _startRadar();
  }

  Future<void> _startRadar() async {
    // Read everything from the context before the first await.
    final settings = context.read<SettingsController>();
    final profile = context.read<ProfileController>();
    await _stopRadar();
    if (!nearbySupported || !mounted) return;
    var direct = settings.nearbyBluetooth && directSupported;
    if (direct && !await ensureDirectPermissions()) {
      direct = false;
      if (mounted) setState(() => _bluetoothFailed = true);
    }
    if (!mounted) return;
    final merged = MergedDiscovery(
      createDiscoveries(
        profile.pseudo,
        wifi: settings.nearbyWifi,
        direct: direct,
      ),
    );
    _discovery = merged;
    await merged.start();
    if (!mounted) return;
    setState(() {
      _bluetoothFailed =
          _bluetoothFailed || merged.failures.containsKey(NearbyTech.bluetooth);
    });
    _sub = merged.rooms.listen((r) {
      if (mounted) setState(() => _rooms = r);
    });
  }

  Future<void> _stopRadar() async {
    await _sub?.cancel();
    _sub = null;
    final d = _discovery;
    _discovery = null;
    _rooms = const [];
    await d?.stop();
  }

  @override
  void dispose() {
    _sub?.cancel();
    _discovery?.stop();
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
    final port = parts.length > 1
        ? int.tryParse(parts[1]) ?? nearbyPort
        : nearbyPort;
    await joinNearbyChannel(context, () => connectByAddress(parts.first, port));
  }

  void _toggle({bool? wifi, bool? bluetooth}) {
    context.read<SettingsController>().update((s) {
      if (wifi != null) s.nearbyWifi = wifi;
      if (bluetooth != null) s.nearbyBluetooth = bluetooth;
      // Keep at least one technology on.
      if (!s.nearbyWifi && !s.nearbyBluetooth) s.nearbyWifi = true;
    });
    _startRadar();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final profile = context.watch<ProfileController>();
    final settings = context.watch<SettingsController>();
    final open = _rooms.where((r) => r.advert.open).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(l.duelRoom),
        actions: [
          IconButton(
            tooltip: l.nearbyHint,
            icon: const Icon(Icons.help_outline_rounded),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                content: Text('${l.nearbyHint}\n\n${l.nearbyTechHint}'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: l.joinByIp,
            icon: const Icon(Icons.dialpad_rounded),
            onPressed: nearbySupported ? _joinByAddress : null,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // The radar takes the room that is left; nothing to scroll.
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: RadarRoom(
                            scanning: true,
                            center: l.vs,
                            height: (box.maxHeight - 120).clamp(220, 380),
                            players: [
                              RadarPlayer(
                                key: 'me',
                                avatar: profile.avatar,
                                name: l.you,
                                frame: AppColors.amber,
                              ),
                              for (final r in open)
                                RadarPlayer(
                                  key: r.advert.id,
                                  avatar: r.advert.avatar,
                                  name: r.advert.name,
                                  // Two lines: the radar label is narrow.
                                  badge:
                                      '${l.playersCount(r.advert.players, r.advert.max)}\n'
                                      '${techLabel(r.techs, l.nearbyWifi, l.nearbyBluetooth)}',
                                  onTap: () =>
                                      joinNearbyChannel(context, r.connect),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        !nearbySupported
                            ? l.nearbyUnsupported
                            : open.isEmpty
                            ? l.nearbySearching
                            : l.tapToJoin,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_bluetoothFailed && settings.nearbyBluetooth)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            l.bluetoothFailed,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.amber),
                          ),
                        ),
                      const SizedBox(height: 10),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        children: [
                          FilterChip(
                            avatar: const Icon3D('globe', size: 20),
                            label: Text(l.nearbyWifi),
                            selected: settings.nearbyWifi,
                            onSelected: (v) => _toggle(wifi: v),
                          ),
                          if (directSupported)
                            FilterChip(
                              avatar: const Icon3D('phone', size: 20),
                              label: Text(l.nearbyBluetooth),
                              selected: settings.nearbyBluetooth,
                              onSelected: (v) => _toggle(bluetooth: v),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: NeonButton(
                label: l.hostRoom,
                icon: Icons.add_rounded,
                onPressed: nearbySupported
                    ? () async {
                        await _stopRadar(); // a phone is host or guest, not both
                        if (!context.mounted) return;
                        await Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                const CreateRoomScreen(nearby: true),
                          ),
                        );
                        if (mounted) _startRadar();
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
