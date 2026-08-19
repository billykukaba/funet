/// Official FUNET → JARVIS Core public client.
///
/// FUNET UI / voice talk only through this façade. Internal engines stay on
/// the server. Local offline helpers (awareness, jarvis_sdk fallback) are
/// adapters — not a second public API.
library;

import 'package:funet/core/jarvis/jarvis_api_client.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// Public Integration Client — single entry for host ↔ JARVIS Core HTTP.
class JarvisClient {
  JarvisClient({JarvisApiClient? api, String? baseUrl})
      : _api = api ?? JarvisApiClient(baseUrl: baseUrl);

  final JarvisApiClient _api;

  /// Base URL used for this client (Web / Android / dart-define).
  String get baseUrl => _api.baseUrl ?? FunetApiEndpoints.jarvisBaseUrl;

  /// Liveness — prefers `/v1/jarvis/status`, falls back to `/health`.
  Future<bool> ping() async {
    final v1 = await _api.pingPath('/v1/jarvis/status');
    if (v1) return true;
    return _api.pingHealth();
  }

  /// Fast command path (compat) — navigation / publish / search heuristics.
  Future<JarvisCommandResponse> sendCommand({
    required String userId,
    required String text,
    String source = 'funet_voice',
  }) {
    return _api.sendCommand(userId: userId, text: text, source: source);
  }

  /// Canonical intelligence turn — `POST /v1/jarvis/turn`.
  ///
  /// Falls back to `/jarvis/core` then `/jarvis/assistant` for older servers.
  Future<JarvisCommandResponse> sendTurn({
    required String userId,
    required String text,
    required Map<String, dynamic> context,
    String source = 'funet_voice',
    String? sessionId,
    String? locale,
  }) async {
    VoicePipelineLog.jarvisApiSent(text);
    var response = await _api.sendTurnV1(
      userId: userId,
      text: text,
      context: context,
      source: source,
      sessionId: sessionId,
      locale: locale,
    );
    if (!response.success && response.action == JarvisActions.unknown) {
      response = await _api.sendCore(
        userId: userId,
        text: text,
        context: context,
        source: source,
      );
    }
    VoicePipelineLog.jarvisApiResponse(response.action, response.message);
    return response;
  }

  /// Chat UI — text reply only (`POST /v1/jarvis/chat/{id}` → `/chat/{id}`).
  Future<JarvisChatResponse> sendChat({
    required String userId,
    required String message,
    required Map<String, dynamic> context,
  }) {
    return _api.sendChatV1(
      userId: userId,
      message: message,
      context: context,
    );
  }
}
