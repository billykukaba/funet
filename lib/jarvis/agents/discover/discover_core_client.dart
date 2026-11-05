import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:funet/core/network/funet_api_endpoints.dart';
import 'package:funet/jarvis/agents/discover/discover_session_context.dart';

/// Thin HTTP bridge FUNET → JARVIS Core `discover_action`.
///
/// No intelligence here. Offline / Core down → caller uses local [DiscoverEngine].
class DiscoverCoreClient {
  const DiscoverCoreClient({this.baseUrl, this.httpClient});

  final String? baseUrl;
  final http.Client? httpClient;

  String get _base => baseUrl ?? FunetApiEndpoints.jarvisBaseUrl;

  Uri _uri(String path) => Uri.parse('$_base$path');

  Future<Map<String, dynamic>?> orchestrate({
    required String text,
    required String userId,
    DiscoverSessionContext? context,
    String surface = 'discover',
    bool execute = false,
    String? pendingPlanId,
    bool? confirm,
    String? pendingAmbiguityId,
    String? selectedCandidate,
  }) async {
    return _post('/discover_action/orchestrate', {
      'text': text,
      'user_id': userId,
      'surface': surface,
      'execute': execute,
      if (context != null) 'context': context.toCorePayload(),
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
    DiscoverSessionContext? context,
    String surface = 'discover',
  }) async {
    return _post('/discover_action/plan', {
      'text': text,
      'user_id': userId,
      'surface': surface,
      if (context != null) 'context': context.toCorePayload(),
    });
  }

  Future<Map<String, dynamic>?> resolveIntent({
    required String text,
    String? contentId,
  }) async {
    return _post('/discover_action/intent', {
      'text': text,
      if (contentId != null) 'content_id': contentId,
    });
  }

  Future<Map<String, dynamic>?> buildContext({
    required String userId,
    DiscoverSessionContext? context,
  }) async {
    return _post('/discover_action/context', {
      'user_id': userId,
      if (context != null) 'context': context.toCorePayload(),
    });
  }

  Future<Map<String, dynamic>?> execute({
    required String text,
    required String userId,
    DiscoverSessionContext? context,
    String surface = 'discover',
    String? pendingPlanId,
    bool? confirm,
    String? pendingAmbiguityId,
    String? selectedCandidate,
  }) async {
    return _post('/discover_action/execute', {
      'text': text,
      'user_id': userId,
      'surface': surface,
      'execute': true,
      if (context != null) 'context': context.toCorePayload(),
      if (pendingPlanId != null) 'pending_plan_id': pendingPlanId,
      if (confirm != null) 'confirm': confirm,
      if (pendingAmbiguityId != null)
        'pending_ambiguity_id': pendingAmbiguityId,
      if (selectedCandidate != null) 'selected_candidate': selectedCandidate,
    });
  }

  Future<Map<String, dynamic>?> dispatchEvent({
    required String userId,
    required String event,
    Map<String, dynamic>? payload,
  }) async {
    return _post('/discover_action/events', {
      'user_id': userId,
      'event': event,
      if (payload != null) 'payload': payload,
    });
  }

  Future<Map<String, dynamic>?> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final client = httpClient ?? http.Client();
    final owned = httpClient == null;
    try {
      final res = await client
          .post(
            _uri(path),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      if (res.statusCode < 200 || res.statusCode >= 300) return null;
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } catch (_) {
      return null;
    } finally {
      if (owned) client.close();
    }
  }
}
