import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import 'online_session.dart';

/// Group voice chat of a room: one WebRTC audio link between every pair of
/// players (a mesh, fine for a handful of players). The server only relays
/// the connection messages; the sound goes straight between the phones.
///
/// Pairing: when two players are in the voice chat, the one with the lower
/// user id sends the offer, so the two never offer at the same time.
class VoiceChat extends ChangeNotifier {
  VoiceChat({
    required this.session,
    required this.roomCode,
    required this.myId,
    required this.peerIds,
  });

  final OnlineSession session;
  final String roomCode;
  final int myId;

  /// The other players currently in the room.
  final List<int> Function() peerIds;

  bool _disposed = false;
  bool active = false;
  bool muted = false;

  /// Set when the microphone could not be opened.
  bool micDenied = false;

  MediaStream? _local;
  StreamSubscription<VoiceSignal>? _sub;
  final Map<int, _Peer> _peers = {};
  final Set<int> _greeted = {};

  /// How many players we hear right now.
  int get connected => _peers.values.where((p) => p.connected).length;

  Future<bool> start() async {
    if (active) return true;
    try {
      _local = await navigator.mediaDevices.getUserMedia({
        'audio': {
          'echoCancellation': true,
          'noiseSuppression': true,
          'autoGainControl': true,
        },
        'video': false,
      });
    } catch (_) {
      micDenied = true;
      notifyListeners();
      return false;
    }
    micDenied = false;
    active = true;
    _setMicEnabled(!muted);
    if (!kIsWeb) {
      try {
        await Helper.setSpeakerphoneOn(true);
      } catch (_) {}
    }
    _sub = session.voiceSignals.listen(_onSignal);
    sync();
    notifyListeners();
    return true;
  }

  /// Greets the players that joined the room since the last call.
  void sync() {
    if (!active) return;
    final ids = peerIds().toSet();
    for (final id in ids) {
      if (_greeted.add(id)) _send(id, 'hello');
    }
    // Players who left: drop their link.
    for (final id in _peers.keys.toList()) {
      if (!ids.contains(id)) _drop(id);
    }
  }

  void setMuted(bool value) {
    muted = value;
    _setMicEnabled(!value);
    notifyListeners();
  }

  void _setMicEnabled(bool on) {
    for (final t in _local?.getAudioTracks() ?? const <MediaStreamTrack>[]) {
      t.enabled = on;
    }
  }

  Future<void> stop() async {
    if (!active) return;
    active = false;
    for (final id in _peers.keys.toList()) {
      _send(id, 'bye');
      _drop(id, notify: false);
    }
    _greeted.clear();
    await _sub?.cancel();
    _sub = null;
    try {
      for (final t in _local?.getTracks() ?? const <MediaStreamTrack>[]) {
        await t.stop();
      }
      await _local?.dispose();
    } catch (_) {}
    _local = null;
    if (!_disposed) notifyListeners();
  }

  // --------------------------------------------------------- signalling

  void _send(int to, String kind, [Map<String, dynamic> data = const {}]) {
    session.api
        ?.post('rooms/$roomCode/voice', {'to': to, 'kind': kind, 'data': data})
        .catchError((Object _) {});
  }

  Future<void> _onSignal(VoiceSignal s) async {
    if (s.room != roomCode || !active) return;
    try {
      switch (s.kind) {
        case 'hello':
          if (_greeted.add(s.from)) _send(s.from, 'hello');
          final p = await _peer(s.from);
          if (myId < s.from && !p.offered) await _offer(p);
        case 'offer':
          final p = await _peer(s.from);
          await p.pc.setRemoteDescription(
            RTCSessionDescription(
              s.data['sdp'] as String?,
              s.data['type'] as String?,
            ),
          );
          p.remoteSet = true;
          final answer = await p.pc.createAnswer();
          await p.pc.setLocalDescription(answer);
          _send(s.from, 'answer', {'sdp': answer.sdp, 'type': answer.type});
          await _flush(p);
        case 'answer':
          final p = _peers[s.from];
          if (p == null) return;
          await p.pc.setRemoteDescription(
            RTCSessionDescription(
              s.data['sdp'] as String?,
              s.data['type'] as String?,
            ),
          );
          p.remoteSet = true;
          await _flush(p);
        case 'ice':
          final p = await _peer(s.from);
          final c = RTCIceCandidate(
            s.data['candidate'] as String?,
            s.data['sdpMid'] as String?,
            s.data['sdpMLineIndex'] as int?,
          );
          if (p.remoteSet) {
            await p.pc.addCandidate(c);
          } else {
            p.pending.add(c);
          }
        case 'bye':
          _greeted.remove(s.from);
          _drop(s.from);
      }
    } catch (e) {
      debugPrint('voice ${s.kind} from ${s.from}: $e');
    }
  }

  Future<_Peer> _peer(int id) async {
    final existing = _peers[id];
    if (existing != null) return existing;
    final pc = await createPeerConnection({
      'iceServers': session.iceServers,
      'sdpSemantics': 'unified-plan',
    });
    final peer = _Peer(id, pc);
    _peers[id] = peer;
    for (final t in _local?.getAudioTracks() ?? const <MediaStreamTrack>[]) {
      await pc.addTrack(t, _local!);
    }
    pc.onIceCandidate = (c) {
      if (c.candidate == null) return;
      _send(id, 'ice', {
        'candidate': c.candidate,
        'sdpMid': c.sdpMid,
        'sdpMLineIndex': c.sdpMLineIndex,
      });
    };
    pc.onConnectionState = (state) {
      peer.connected =
          state == RTCPeerConnectionState.RTCPeerConnectionStateConnected;
      if (!_disposed) notifyListeners();
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed) {
        // Start over with this player at the next hello.
        _drop(id);
        _greeted.remove(id);
        sync();
      }
    };
    return peer;
  }

  Future<void> _offer(_Peer p) async {
    p.offered = true;
    final offer = await p.pc.createOffer({'offerToReceiveAudio': true});
    await p.pc.setLocalDescription(offer);
    _send(p.id, 'offer', {'sdp': offer.sdp, 'type': offer.type});
  }

  Future<void> _flush(_Peer p) async {
    for (final c in p.pending) {
      await p.pc.addCandidate(c);
    }
    p.pending.clear();
  }

  void _drop(int id, {bool notify = true}) {
    final p = _peers.remove(id);
    if (p == null) return;
    p.pc.close();
    if (notify && !_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    stop();
    super.dispose();
  }
}

class _Peer {
  _Peer(this.id, this.pc);

  final int id;
  final RTCPeerConnection pc;
  bool offered = false;
  bool remoteSet = false;
  bool connected = false;
  final List<RTCIceCandidate> pending = [];
}
