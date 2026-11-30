import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import 'online_session.dart';

/// Group voice chat of a room: one WebRTC audio link between every pair of
/// players (a mesh, fine for a handful of players). The server only relays
/// the connection messages; the sound goes straight between the phones.
///
/// Pairing: every player sends `hello` to the others when joining the chat;
/// a first hello is always answered (`reply`), and the player with the lower
/// user id then sends the offer, so two players never offer at once. Each
/// run carries a random `session` id, so a player who restarts is seen as a
/// new peer and the old link is dropped.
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

  final String _sessionId = Random().nextInt(1 << 31).toRadixString(36);
  bool _disposed = false;
  bool active = false;
  bool muted = false;

  /// Set when the microphone could not be opened.
  bool micDenied = false;

  /// Bumped at every stop: work started before it must not go on.
  int _generation = 0;
  Future<bool>? _starting;
  MediaStream? _local;
  StreamSubscription<VoiceSignal>? _sub;
  final Map<int, _Peer> _peers = {};
  final Set<int> _greeted = {};

  /// Signals of one player are handled one after the other.
  final Map<int, Future<void>> _queues = {};

  /// How many players we hear right now.
  int get connected => _peers.values.where((p) => p.connected).length;

  Future<bool> start() => _starting ??= _start().whenComplete(() {
    _starting = null;
  });

  Future<bool> _start() async {
    if (active) return true;
    final generation = _generation;
    MediaStream stream;
    try {
      stream = await navigator.mediaDevices.getUserMedia({
        'audio': {
          'echoCancellation': true,
          'noiseSuppression': true,
          'autoGainControl': true,
        },
        'video': false,
      });
    } catch (_) {
      micDenied = true;
      if (!_disposed) notifyListeners();
      return false;
    }
    if (_disposed || generation != _generation) {
      // The screen was closed while the permission dialog was open.
      await _stopStream(stream);
      return false;
    }
    micDenied = false;
    _local = stream;
    active = true;
    _setMicEnabled(!muted);
    await _speaker(true);
    _sub = session.voiceSignals.listen(_enqueue);
    sync();
    notifyListeners();
    return true;
  }

  /// Greets the players that joined the room since the last call.
  void sync() {
    if (!active) return;
    final ids = peerIds().toSet();
    for (final id in ids) {
      if (_greeted.add(id)) {
        _send(id, 'hello', {'session': _sessionId, 'reply': false});
      }
    }
    // Players who left: drop their link.
    for (final id in _peers.keys.toList()) {
      if (!ids.contains(id)) _drop(id);
    }
    _greeted.removeWhere((id) => !ids.contains(id));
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

  Future<void> _speaker(bool on) async {
    if (kIsWeb) return;
    try {
      await Helper.setSpeakerphoneOn(on);
    } catch (_) {}
  }

  Future<void> _stopStream(MediaStream stream) async {
    try {
      for (final t in stream.getTracks()) {
        await t.stop();
      }
      await stream.dispose();
    } catch (_) {}
  }

  Future<void> stop() async {
    _generation++;
    if (!active) return;
    active = false;
    for (final id in _peers.keys.toList()) {
      _send(id, 'bye');
      _drop(id, notify: false);
    }
    _greeted.clear();
    _queues.clear();
    await _sub?.cancel();
    _sub = null;
    final local = _local;
    _local = null;
    if (local != null) await _stopStream(local);
    await _speaker(false);
    if (!_disposed) notifyListeners();
  }

  // --------------------------------------------------------- signalling

  void _send(int to, String kind, [Map<String, dynamic> data = const {}]) {
    session.api
        ?.post('rooms/$roomCode/voice', {'to': to, 'kind': kind, 'data': data})
        .catchError((Object _) {});
  }

  void _enqueue(VoiceSignal s) {
    if (s.room != roomCode || !active) return;
    final generation = _generation;
    final previous = _queues[s.from] ?? Future<void>.value();
    _queues[s.from] = previous.then((_) async {
      if (!active || generation != _generation) return;
      try {
        await _handle(s, generation);
      } catch (e) {
        debugPrint('voice ${s.kind} from ${s.from}: $e');
      }
    });
  }

  Future<void> _handle(VoiceSignal s, int generation) async {
    final remoteSession = s.data['session'] as String?;
    switch (s.kind) {
      case 'hello':
        final isReply = s.data['reply'] == true;
        var peer = _peers[s.from];
        // A first hello from a player we already hold means they restarted.
        if (peer != null && remoteSession != peer.remoteSession) {
          _drop(s.from);
          peer = null;
        }
        if (!isReply) {
          _greeted.add(s.from);
          _send(s.from, 'hello', {'session': _sessionId, 'reply': true});
        }
        peer ??= await _newPeer(s.from, remoteSession, generation);
        if (peer == null) return;
        if (myId < s.from && !peer.offered) await _offer(peer, generation);
      case 'offer':
        var peer = _peers[s.from];
        if (peer != null && remoteSession != peer.remoteSession) {
          _drop(s.from);
          peer = null;
        }
        peer ??= await _newPeer(s.from, remoteSession, generation);
        if (peer == null) return;
        await peer.pc.setRemoteDescription(
          RTCSessionDescription(
            s.data['sdp'] as String?,
            s.data['type'] as String?,
          ),
        );
        peer.remoteSet = true;
        final answer = await peer.pc.createAnswer();
        if (generation != _generation) return;
        await peer.pc.setLocalDescription(answer);
        _send(s.from, 'answer', {
          'sdp': answer.sdp,
          'type': answer.type,
          'session': _sessionId,
        });
        await _flush(peer);
      case 'answer':
        final peer = _peers[s.from];
        if (peer == null) return;
        await peer.pc.setRemoteDescription(
          RTCSessionDescription(
            s.data['sdp'] as String?,
            s.data['type'] as String?,
          ),
        );
        peer.remoteSet = true;
        await _flush(peer);
      case 'ice':
        final peer = _peers[s.from];
        if (peer == null) return;
        final c = RTCIceCandidate(
          s.data['candidate'] as String?,
          s.data['sdpMid'] as String?,
          s.data['sdpMLineIndex'] as int?,
        );
        if (peer.remoteSet) {
          await peer.pc.addCandidate(c);
        } else {
          peer.pending.add(c);
        }
      case 'bye':
        _greeted.remove(s.from);
        _drop(s.from);
    }
  }

  Future<_Peer?> _newPeer(int id, String? remoteSession, int generation) async {
    final pc = await createPeerConnection({
      'iceServers': session.iceServers,
      'sdpSemantics': 'unified-plan',
    });
    if (generation != _generation || !active) {
      await pc.close();
      await pc.dispose();
      return null;
    }
    final peer = _Peer(id, pc, remoteSession);
    _peers[id] = peer;
    for (final t in _local?.getAudioTracks() ?? const <MediaStreamTrack>[]) {
      await pc.addTrack(t, _local!);
    }
    pc.onIceCandidate = (c) {
      if (c.candidate == null || !identical(_peers[id], peer)) return;
      _send(id, 'ice', {
        'candidate': c.candidate,
        'sdpMid': c.sdpMid,
        'sdpMLineIndex': c.sdpMLineIndex,
      });
    };
    pc.onConnectionState = (state) {
      // A callback of a link we already replaced must not touch the new one.
      if (!identical(_peers[id], peer)) return;
      peer.connected =
          state == RTCPeerConnectionState.RTCPeerConnectionStateConnected;
      if (peer.connected) _speaker(true); // iOS may reset the route
      if (!_disposed) notifyListeners();
      if (state == RTCPeerConnectionState.RTCPeerConnectionStateFailed) {
        // Start over with this player.
        _drop(id);
        _greeted.remove(id);
        sync();
      }
    };
    return peer;
  }

  Future<void> _offer(_Peer p, int generation) async {
    p.offered = true;
    final offer = await p.pc.createOffer({'offerToReceiveAudio': true});
    if (generation != _generation) return;
    await p.pc.setLocalDescription(offer);
    _send(p.id, 'offer', {
      'sdp': offer.sdp,
      'type': offer.type,
      'session': _sessionId,
    });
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
    p.pc.onIceCandidate = null;
    p.pc.onConnectionState = null;
    () async {
      try {
        await p.pc.close();
        await p.pc.dispose();
      } catch (_) {}
    }();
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
  _Peer(this.id, this.pc, this.remoteSession);

  final int id;
  final RTCPeerConnection pc;

  /// Random id of the other player's current run of the voice chat.
  final String? remoteSession;
  bool offered = false;
  bool remoteSet = false;
  bool connected = false;
  final List<RTCIceCandidate> pending = [];
}
