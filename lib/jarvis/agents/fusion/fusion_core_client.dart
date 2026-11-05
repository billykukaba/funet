import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:funet/core/network/funet_api_endpoints.dart';
import 'package:funet/jarvis/agents/fusion/fusion_session_context.dart';

/// Thin HTTP bridge FUNET → JARVIS Core `fusion_action`.
///
/// Does not contain intelligence. Voice and text share the same endpoints.
/// Offline / Core down → caller falls back to local [FusionEngine] façade.
class FusionCoreClient {
  const FusionCoreClient({this.baseUrl, this.httpClient});

  final String? baseUrl;
  final http.Client? httpClient;

  String get _base => baseUrl ?? FunetApiEndpoints.jarvisBaseUrl;

  Uri _uri(String path) => Uri.parse('$_base$path');

  Future<Map<String, dynamic>?> buildUniversalContext({
    required String userId,
    FusionSessionContext? context,
    String surface = 'fusion',
    String? preferredLanguage,
    Map<String, dynamic>? extras,
  }) async {
    return _post('/fusion_action/context', {
      'user_id': userId,
      'surface': surface,
      if (context != null) 'context': context.toCorePayload(),
      if (preferredLanguage != null) 'preferred_language': preferredLanguage,
      if (extras != null) 'extras': extras,
    });
  }

  Future<Map<String, dynamic>?> orchestrate({
    required String text,
    required String userId,
    FusionSessionContext? context,
    String surface = 'fusion',
    bool execute = false,
    String? lastRoom,
    String? pendingPlanId,
    bool? confirm,
    String? pendingAmbiguityId,
    String? selectedCandidate,
  }) async {
    return _post('/fusion_action/orchestrate', {
      'text': text,
      'user_id': userId,
      'surface': surface,
      'execute': execute,
      if (context != null) 'context': context.toCorePayload(),
      if (lastRoom != null) 'last_room': lastRoom,
      if (pendingPlanId != null) 'pending_plan_id': pendingPlanId,
      if (confirm != null) 'confirm': confirm,
      if (pendingAmbiguityId != null)
        'pending_ambiguity_id': pendingAmbiguityId,
      if (selectedCandidate != null) 'selected_candidate': selectedCandidate,
    });
  }

  Future<Map<String, dynamic>?> plan({
    required String text,
    required String userId,
    FusionSessionContext? context,
    String surface = 'fusion',
  }) async {
    return _post('/fusion_action/plan', {
      'text': text,
      'user_id': userId,
      'surface': surface,
      if (context != null) 'context': context.toCorePayload(),
    });
  }

  Future<Map<String, dynamic>?> resolveIntent({
    required String text,
    String? lastRoom,
    bool pendingPlan = false,
  }) async {
    return _post('/fusion_action/intent', {
      'text': text,
      if (lastRoom != null) 'last_room': lastRoom,
      'pending_plan_id': pendingPlan,
    });
  }

  Future<Map<String, dynamic>?> buildRecap({
    required String userId,
    FusionSessionContext? context,
    String level = 'STANDARD',
    String surface = 'fusion',
  }) async {
    return _post('/fusion_action/recap', {
      'user_id': userId,
      'surface': surface,
      'level': level,
      if (context != null) 'context': context.toCorePayload(),
    });
  }

  Future<Map<String, dynamic>?> dispatchEvent({
    required String userId,
    required String event,
    String? fusionId,
    String? roomId,
    Map<String, dynamic>? payload,
  }) async {
    return _post('/fusion_action/events', {
      'user_id': userId,
      'event': event,
      if (fusionId != null) 'fusion_id': fusionId,
      if (roomId != null) 'room_id': roomId,
      if (payload != null) 'payload': payload,
    });
  }

  Future<Map<String, dynamic>?> createAutomation({
    required String text,
    required String userId,
    FusionSessionContext? context,
    bool sessionOnly = true,
  }) async {
    return _post('/fusion_action/automations', {
      'text': text,
      'user_id': userId,
      'session_only': sessionOnly,
      if (context != null) 'context': context.toCorePayload(),
    });
  }

  Future<Map<String, dynamic>?> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final client = httpClient ?? http.Client();
    final owned = httpClient == null;
    try {
      final response = await client
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return {
          'status': 'FAILED',
          'message': 'Fusion Core HTTP ${response.statusCode}',
          'error': response.body,
        };
      }
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) return decoded;
      return {'status': 'SUCCESS', 'data': decoded};
    } catch (e) {
      return {
        'status': 'FAILED',
        'message': 'Impossible de joindre JARVIS Core Fusion.',
        'error': e.toString(),
      };
    } finally {
      if (owned) client.close();
    }
  }
}
