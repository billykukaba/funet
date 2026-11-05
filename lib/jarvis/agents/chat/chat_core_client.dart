import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:funet/core/network/funet_api_endpoints.dart';
import 'package:funet/jarvis/agents/chat/chat_session_context.dart';

/// Thin HTTP bridge FUNET → JARVIS Core `chat_action`.
///
/// No intelligence here. Offline / Core down → caller uses local [ChatEngine].
class ChatCoreClient {
  const ChatCoreClient({this.baseUrl, this.httpClient});

  final String? baseUrl;
  final http.Client? httpClient;

  String get _base => baseUrl ?? FunetApiEndpoints.jarvisBaseUrl;

  Uri _uri(String path) => Uri.parse('$_base$path');

  Future<Map<String, dynamic>?> orchestrate({
    required String text,
    required String userId,
    ChatSessionContext? context,
    String surface = 'chat',
    bool execute = false,
    String? lastContact,
    String? pendingPlanId,
    bool? confirm,
    String? pendingAmbiguityId,
    String? selectedCandidate,
  }) async {
    return _post('/chat_action/orchestrate', {
      'text': text,
      'user_id': userId,
      'surface': surface,
      'execute': execute,
      if (context != null) 'context': context.toCorePayload(),
      if (lastContact != null) 'last_contact': lastContact,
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
    ChatSessionContext? context,
    String surface = 'chat',
  }) async {
    return _post('/chat_action/plan', {
      'text': text,
      'user_id': userId,
      'surface': surface,
      if (context != null) 'context': context.toCorePayload(),
    });
  }

  Future<Map<String, dynamic>?> resolveIntent({
    required String text,
    String? lastContact,
  }) async {
    return _post('/chat_action/intent', {
      'text': text,
      if (lastContact != null) 'last_contact': lastContact,
    });
  }

  Future<Map<String, dynamic>?> buildContext({
    required String userId,
    ChatSessionContext? context,
    Map<String, dynamic>? extras,
  }) async {
    return _post('/chat_action/context', {
      'user_id': userId,
      if (context != null) 'context': context.toCorePayload(),
      if (extras != null) 'extras': extras,
    });
  }

  Future<Map<String, dynamic>?> execute({
    required String text,
    required String userId,
    ChatSessionContext? context,
    String surface = 'chat',
    String? lastContact,
  }) async {
    return _post('/chat_action/execute', {
      'text': text,
      'user_id': userId,
      'surface': surface,
      'execute': true,
      if (context != null) 'context': context.toCorePayload(),
      if (lastContact != null) 'last_contact': lastContact,
    });
  }

  Future<Map<String, dynamic>?> statusCount({
    required List<Map<String, dynamic>> statuses,
  }) async {
    return _post('/chat_action/status_count', {'statuses': statuses});
  }

  Future<Map<String, dynamic>?> statusViewed({
    required String userId,
    required String statusId,
    List<Map<String, dynamic>>? statuses,
  }) async {
    return _post('/chat_action/status_viewed', {
      'user_id': userId,
      'status_id': statusId,
      if (statuses != null) 'statuses': statuses,
    });
  }

  Future<Map<String, dynamic>?> dispatchEvent({
    required String userId,
    required String event,
    String? conversationId,
    Map<String, dynamic>? payload,
  }) async {
    return _post('/chat_action/events', {
      'user_id': userId,
      'event': event,
      if (conversationId != null) 'conversation_id': conversationId,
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
