// Web-only peer. Loaded when dart.library.html is present.
// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:html' as html;

import 'package:funet/core/omni/funet_call_link.dart';
import 'package:funet/core/omni/omni_api_client.dart';

/// One browser peer. It stays unconnected until another device answers.
class WebFunetCallLink implements FunetCallLink {
  WebFunetCallLink(this._client);

  final OmniApiClient _client;
  html.RtcPeerConnection? _peer;
  String _userId = '';
  String _sessionId = '';

  @override
  bool get available => true;

  @override
  Future<FunetCallLinkStatus> open({
    required String userId,
    required String sessionId,
  }) async {
    await close();
    _userId = userId;
    _sessionId = sessionId;
    final peer = html.RtcPeerConnection({
      'iceServers': [
        {'urls': 'stun:stun.l.google.com:19302'},
      ],
    });
    _peer = peer;
    final offer = await peer.createOffer({
      'offerToReceiveAudio': true,
      'offerToReceiveVideo': true,
    });
    await peer.setLocalDescription(offer);
    final sdp = offer.sdp ?? '';
    if (sdp.isEmpty) {
      return const FunetCallLinkStatus(
        available: true,
        connected: false,
        state: 'error',
        detail: 'Offre vide.',
      );
    }
    final stored = await _client.postCallSignal(
      userId: userId,
      sessionId: sessionId,
      role: 'offer',
      payload: sdp,
    );
    if (!stored) {
      return const FunetCallLinkStatus(
        available: true,
        connected: false,
        state: 'error',
        detail: 'La signalisation n\'a pas accepté l\'offre.',
      );
    }
    final answer = await _client.readCallSignal(
      userId: userId,
      sessionId: sessionId,
      role: 'answer',
    );
    if (answer.isNotEmpty) {
      await peer.setRemoteDescription(html.RtcSessionDescription({
        'type': 'answer',
        'sdp': answer,
      }));
    }
    final ice = peer.iceConnectionState ?? 'new';
    final connected = ice == 'connected';
    return FunetCallLinkStatus(
      available: true,
      connected: connected,
      state: answer.isEmpty ? 'waiting' : ice,
      detail: answer.isEmpty
          ? 'Offre envoyée. Aucun second appareil n\'a répondu. TURN n\'est pas configuré.'
          : 'Réponse reçue. État ICE : $ice',
    );
  }

  @override
  Future<void> close() async {
    _peer?.close();
    _peer = null;
    if (_userId.isEmpty || _sessionId.isEmpty) return;
    await _client.dropCallSignal(userId: _userId, sessionId: _sessionId);
    _userId = '';
    _sessionId = '';
  }
}

FunetCallLink createFunetCallLink(OmniApiClient client) => WebFunetCallLink(client);
