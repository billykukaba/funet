import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// HTTP client for Jarvis Core — commands, assistant, chat, and domain assists.
class JarvisApiClient {
  const JarvisApiClient({this.baseUrl});

  final String? baseUrl;

  /// Conservé pour compatibilité CLI / tests.
  static String get defaultBaseUrl => FunetApiEndpoints.jarvisBaseUrl;

  String get _base => baseUrl ?? FunetApiEndpoints.jarvisBaseUrl;

  Uri _uri(String path) => Uri.parse('$_base$path');

  Uri get _commandUri => _uri('/jarvis/command');

  Future<bool> pingHealth() async {
    try {
      final response = await http
          .get(_uri('/health'))
          .timeout(const Duration(seconds: 3));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<bool> pingPath(String path) async {
    try {
      final response =
          await http.get(_uri(path)).timeout(const Duration(seconds: 3));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisCommandResponse> sendCommand({
    required String userId,
    required String text,
    String source = 'funet_voice',
  }) async {
    try {
      final response = await http
          .post(
            _commandUri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'text': text,
              'source': source,
            }),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCommandResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }

      return JarvisCommandResponse(
        success: false,
        action: 'UNKNOWN',
        message: 'Jarvis est indisponible (${response.statusCode}).',
        payload: const {},
      );
    } catch (_) {
      return const JarvisCommandResponse(
        success: false,
        action: 'UNKNOWN',
        message: 'Impossible de joindre Jarvis. Vérifiez que le serveur est démarré.',
        payload: {},
      );
    }
  }

  Future<JarvisCommandResponse> sendAssistant({
    required String userId,
    required String text,
    required Map<String, dynamic> context,
    String source = 'funet_voice',
  }) async {
    VoicePipelineLog.jarvisApiSent(text);
    final response = await _postAssistant(
      path: '/jarvis/assistant',
      userId: userId,
      text: text,
      source: source,
      context: context,
    );
    VoicePipelineLog.jarvisApiResponse(response.action, response.message);
    return response;
  }

  Future<JarvisCommandResponse> sendCore({
    required String userId,
    required String text,
    required Map<String, dynamic> context,
    String source = 'funet_voice',
  }) async {
    VoicePipelineLog.jarvisApiSent(text);
    var response = await _postAssistant(
      path: '/jarvis/core',
      userId: userId,
      text: text,
      source: source,
      context: context,
    );
    // Retrocompat if older jarvis_core builds lack /jarvis/core.
    if (!response.success && response.action == JarvisActions.unknown) {
      response = await _postAssistant(
        path: '/jarvis/assistant',
        userId: userId,
        text: text,
        source: source,
        context: context,
      );
    }
    VoicePipelineLog.jarvisApiResponse(response.action, response.message);
    return response;
  }

  Future<JarvisCommandResponse> sendTurnV1({
    required String userId,
    required String text,
    required Map<String, dynamic> context,
    String source = 'funet_voice',
    String? sessionId,
    String? locale,
  }) {
    return _postAssistant(
      path: '/v1/jarvis/turn',
      userId: userId,
      text: text,
      source: source,
      context: context,
      sessionId: sessionId,
      locale: locale,
    );
  }

  Future<JarvisChatResponse> sendChat({
    required String userId,
    required String message,
    required Map<String, dynamic> context,
  }) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) {
      return const JarvisChatResponse(reply: 'Écris un message pour commencer.');
    }

    try {
      final response = await http
          .post(
            _uri('/chat/$userId'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': trimmed,
              'context': context,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisChatResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }

      return JarvisChatResponse(
        reply: 'Jarvis est indisponible (${response.statusCode}).',
      );
    } catch (_) {
      return const JarvisChatResponse(
        reply: 'Impossible de joindre Jarvis. Vérifiez le serveur.',
      );
    }
  }

  Future<JarvisChatResponse> sendChatV1({
    required String userId,
    required String message,
    required Map<String, dynamic> context,
  }) async {
    final v1 = await _sendChatPath(
      path: '/v1/jarvis/chat/$userId',
      message: message,
      context: context,
    );
    if (!v1.isUnavailable) return v1;
    return sendChat(userId: userId, message: message, context: context);
  }

  Future<JarvisChatResponse> _sendChatPath({
    required String path,
    required String message,
    required Map<String, dynamic> context,
  }) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) {
      return const JarvisChatResponse(
          reply: 'Écris un message pour commencer.');
    }

    try {
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'message': trimmed,
              'context': context,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisChatResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }

      return JarvisChatResponse(
        reply: 'Jarvis est momentanément indisponible.',
        isUnavailable: true,
      );
    } catch (_) {
      return const JarvisChatResponse(
        reply: 'Jarvis est momentanément indisponible.',
        isUnavailable: true,
      );
    }
  }

  Future<JarvisCommandResponse> _postAssistant({
    required String path,
    required String userId,
    required String text,
    required String source,
    Map<String, dynamic>? context,
    String? sessionId,
    String? locale,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return const JarvisCommandResponse(
        success: false,
        action: JarvisActions.unknown,
        message: 'Je n\'ai rien entendu, réessaie.',
        payload: {},
      );
    }

    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': trimmed,
        'source': source,
      };
      if (context != null) {
        body['context'] = context;
      }
      if (sessionId != null && sessionId.isNotEmpty) {
        body['sessionId'] = sessionId;
      }
      if (locale != null && locale.isNotEmpty) {
        body['locale'] = locale;
      }

      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCommandResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }

      return JarvisCommandResponse(
        success: false,
        action: JarvisActions.unknown,
        message: 'Jarvis est indisponible (${response.statusCode}).',
        payload: const {},
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisCommandResponse(
        success: false,
        action: JarvisActions.unknown,
        message:
            'Impossible de joindre Jarvis. Vérifiez que le serveur est démarré.',
        payload: {},
      );
    }
  }

  Future<JarvisAnticipationAssistResponse> _postAnticipation(
    String path, {
    required String userId,
    String text = '',
    bool deep = false,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'deep': deep,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisAnticipationAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisAnticipationAssistResponse(
        success: false,
        message: 'Anticipation failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisAnticipationAssistResponse(
        success: false,
        message: 'Impossible de joindre Anticipation. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisCausalReasoningAssistResponse> _postCausalReasoning(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    String? action,
    List<dynamic>? options,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (action != null) 'action': action,
        if (options != null) 'options': options,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCausalReasoningAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisCausalReasoningAssistResponse(
        success: false,
        message: 'Causal reasoning failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisCausalReasoningAssistResponse(
        success: false,
        message:
            'Impossible de joindre Causal Reasoning. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisCorrectionAssistResponse> _postCorrection(
    String path, {
    required String userId,
    String text = '',
    String kind = 'general',
    String? actionId,
    bool? success,
    String? errorCode,
    String? detail,
    double? confidence,
    String? expected,
    String? actual,
    Map<String, dynamic> params = const {},
    Map<String, dynamic> context = const {},
    bool consentStore = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'kind': kind,
        if (actionId != null) 'actionId': actionId,
        if (success != null) 'success': success,
        if (errorCode != null) 'errorCode': errorCode,
        if (detail != null) 'detail': detail,
        if (confidence != null) 'confidence': confidence,
        if (expected != null) 'expected': expected,
        if (actual != null) 'actual': actual,
        'params': params,
        'context': context,
        'consentStore': consentStore,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCorrectionAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisCorrectionAssistResponse(
        success: false,
        message: 'Correction failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisCorrectionAssistResponse(
        success: false,
        message:
            'Impossible de joindre Self Correction. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisCreativeAssistResponse> _postCreative(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    String? draftId,
    String? variantId,
    String? jobId,
    Map<String, dynamic>? image,
    Map<String, dynamic>? funetState,
    bool explicitPublish = false,
    int? count,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (draftId != null) 'draftId': draftId,
        if (variantId != null) 'variantId': variantId,
        if (jobId != null) 'jobId': jobId,
        if (image != null) 'image': image,
        if (funetState != null) 'funetState': funetState,
        'explicitPublish': explicitPublish,
        if (count != null) 'count': count,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCreativeAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisCreativeAssistResponse(
        success: false,
        message: 'Creative failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisCreativeAssistResponse(
        success: false,
        message:
            'Impossible de joindre Creative Intelligence. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisCreatorAssistResponse> _postCreator(
    String path, {
    required String userId,
    required String text,
    String mediaType = 'text',
    List<String> mediaHints = const [],
    String surface = 'post',
    String? style,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'mediaType': mediaType,
        'mediaHints': mediaHints,
        'surface': surface,
        if (style != null && style.isNotEmpty) 'style': style,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCreatorAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisCreatorAssistResponse(
        success: false,
        message: 'Jarvis Creator indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisCreatorAssistResponse(
        success: false,
        message:
            'Impossible de joindre Creator Intelligence. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisDecisionAssistResponse> _postDecision(
    String path, {
    required String userId,
    String text = '',
    String? optionId,
    Map<String, dynamic> context = const {},
    bool consentStore = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (optionId != null) 'optionId': optionId,
        'context': context,
        'consentStore': consentStore,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisDecisionAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisDecisionAssistResponse(
        success: false,
        message: 'Decision failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisDecisionAssistResponse(
        success: false,
        message:
            'Impossible de joindre Decision Assistant. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisDeepReasoningAssistResponse> _postDeepReasoning(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    String? depth,
    Map<String, dynamic> funetState = const {},
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (depth != null && depth.isNotEmpty) 'depth': depth,
        if (funetState.isNotEmpty) 'funetState': funetState,
        if (context.isNotEmpty) 'context': context,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisDeepReasoningAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisDeepReasoningAssistResponse(
        success: false,
        message: 'Deep reasoning failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisDeepReasoningAssistResponse(
        success: false,
        message: 'Impossible de joindre Deep Reasoning. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisDistributedAssistResponse> _postDistributed(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    String? sessionId,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (sessionId != null) 'sessionId': sessionId,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisDistributedAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisDistributedAssistResponse(
        success: false,
        message: 'Distributed failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisDistributedAssistResponse(
        success: false,
        message:
            'Impossible de joindre Distributed Intelligence. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisEvolutionAssistResponse> _postEvolution(
    String path, {
    required String userId,
    String text = '',
    String capability = 'action',
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'capability': capability,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisEvolutionAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisEvolutionAssistResponse(
        success: false,
        message: 'Evolution failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisEvolutionAssistResponse(
        success: false,
        message: 'Impossible de joindre Evolution. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisFusionAssistResponse> _postFusion(
    String path, {
    required String userId,
    String sessionId = '',
    String mode = 'video',
    String phase = 'live',
    List<Map<String, dynamic>> participants = const [],
    int durationSeconds = 0,
    String question = '',
    String transcriptSnippet = '',
    List<String> highlights = const [],
    String surface = 'fusion',
    String? targetLocale,
    bool consentPersist = false,
    Map<String, dynamic>? context,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'sessionId': sessionId,
        'mode': mode,
        'phase': phase,
        'participants': participants,
        'durationSeconds': durationSeconds,
        'question': question,
        'transcriptSnippet': transcriptSnippet,
        'highlights': highlights,
        'surface': surface,
        'consentPersist': consentPersist,
        'context': context ?? <String, dynamic>{},
        if (targetLocale != null) 'targetLocale': targetLocale,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisFusionAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisFusionAssistResponse(
        success: false,
        message: 'Jarvis Fusion indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisFusionAssistResponse(
        success: false,
        message:
            'Impossible de joindre Fusion Intelligence. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisGoalsAssistResponse> _postGoals(
    String path, {
    required String userId,
    String? goalId,
    String? runId,
    String title = '',
    String description = '',
    String question = '',
    String status = 'active',
    String priority = 'medium',
    double? progress,
    List<Map<String, dynamic>> steps = const [],
    List<Map<String, dynamic>> participants = const [],
    String visibility = 'private',
    String surface = 'me',
    bool consentStore = false,
    bool confirm = false,
    bool confirmReplan = false,
    bool forceFail = false,
    bool force = false,
    Map<String, dynamic>? hostResult,
    Map<String, dynamic>? context,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        if (goalId != null) 'goalId': goalId,
        if (runId != null) 'runId': runId,
        'title': title,
        'description': description,
        'question': question,
        'status': status,
        'priority': priority,
        if (progress != null) 'progress': progress,
        'steps': steps,
        'participants': participants,
        'visibility': visibility,
        'surface': surface,
        'consentStore': consentStore,
        'confirm': confirm,
        'confirmReplan': confirmReplan,
        'forceFail': forceFail,
        'force': force,
        if (hostResult != null) 'hostResult': hostResult,
        'context': context ?? <String, dynamic>{},
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisGoalsAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisGoalsAssistResponse(
        success: false,
        message: 'Jarvis Goals indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisGoalsAssistResponse(
        success: false,
        message:
            'Impossible de joindre Goal & Collaboration. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisHealthAssistResponse> _postHealth(
    String path, {
    required String userId,
    String text = '',
    String? component,
    String? action,
    String? status,
    String? operation,
    double? latencyMs,
    String? hostApiVersion,
    bool developer = false,
    String reason = 'incomprehensible',
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (component != null) 'component': component,
        if (action != null) 'action': action,
        if (status != null) 'status': status,
        if (operation != null) 'operation': operation,
        if (latencyMs != null) 'latencyMs': latencyMs,
        if (hostApiVersion != null) 'hostApiVersion': hostApiVersion,
        'developer': developer,
        'reason': reason,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisHealthAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisHealthAssistResponse(
        success: false,
        message: 'Health failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisHealthAssistResponse(
        success: false,
        message:
            'Impossible de joindre System Health. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisIntentAssistResponse> _postIntent(
    String path, {
    required String userId,
    String text = '',
    String source = 'funet_voice',
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'source': source,
        'context': context,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisIntentAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisIntentAssistResponse(
        success: false,
        message: 'Jarvis Intent indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisIntentAssistResponse(
        success: false,
        message:
            'Impossible de joindre Intent. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisKnowledgeGraphAssistResponse> _postKnowledgeGraph(
    String path, {
    required String userId,
    String text = '',
    String scope = 'PRIVATE',
    String? focus,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (focus != null) 'focus': focus,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisKnowledgeGraphAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisKnowledgeGraphAssistResponse(
        success: false,
        message: 'Knowledge graph failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisKnowledgeGraphAssistResponse(
        success: false,
        message:
            'Impossible de joindre Knowledge Graph. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisKnowledgeSynthesisAssistResponse> _postKnowledgeSynthesis(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    String? depth,
    bool offline = false,
    List<dynamic>? options,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        'offline': offline,
        if (depth != null) 'depth': depth,
        if (options != null) 'options': options,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisKnowledgeSynthesisAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisKnowledgeSynthesisAssistResponse(
        success: false,
        message: 'Knowledge synthesis failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisKnowledgeSynthesisAssistResponse(
        success: false,
        message:
            'Impossible de joindre Knowledge Synthesis. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisLearningAssistResponse> _postLearning(
    String path, {
    required String userId,
    String text = '',
    String? key,
    Object? value,
    String signal = '',
    String category = 'preference',
    String? entryId,
    String? prefKey,
    String? suggestionId,
    String? choice,
    String? goalType,
    bool? accepted,
    bool temporary = false,
    int? ttlSeconds,
    List<String> agentsUsed = const [],
    bool success = true,
    Map<String, dynamic> context = const {},
    bool consentStore = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (key != null) 'key': key,
        if (value != null) 'value': value,
        'signal': signal,
        'category': category,
        if (entryId != null) 'entryId': entryId,
        if (prefKey != null) 'prefKey': prefKey,
        if (suggestionId != null) 'suggestionId': suggestionId,
        if (choice != null) 'choice': choice,
        if (goalType != null) 'goalType': goalType,
        if (accepted != null) 'accepted': accepted,
        'temporary': temporary,
        if (ttlSeconds != null) 'ttlSeconds': ttlSeconds,
        'agentsUsed': agentsUsed,
        'success': success,
        'context': context,
        'consentStore': consentStore,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisLearningAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisLearningAssistResponse(
        success: false,
        message: 'Learning failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisLearningAssistResponse(
        success: false,
        message:
            'Impossible de joindre Adaptive Learning. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisMissionAssistResponse> _postMission(
    String path, {
    required String userId,
    String text = '',
    String? missionId,
    String scope = 'private',
    bool approved = false,
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        'approved': approved,
        if (missionId != null && missionId.isNotEmpty) 'missionId': missionId,
        if (context.isNotEmpty) 'context': context,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisMissionAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisMissionAssistResponse(
        success: false,
        message: 'Mission failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisMissionAssistResponse(
        success: false,
        message: 'Impossible de joindre Mission Execution. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisMissionOrchestrationAssistResponse> _postMissionOrchestration(
    String path, {
    required String userId,
    String text = '',
    String? orchestrationId,
    bool approved = false,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'approved': approved,
        if (orchestrationId != null) 'orchestrationId': orchestrationId,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 25));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisMissionOrchestrationAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisMissionOrchestrationAssistResponse(
        success: false,
        message: 'Mission orchestration failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisMissionOrchestrationAssistResponse(
        success: false,
        message: 'Impossible de joindre Mission Orchestration. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisMultilingualAssistResponse> _postMultilingual(
    String path, {
    required String userId,
    String text = '',
    String? sourceLocale,
    String targetLocale = 'en',
    String surface = 'chat',
    String? sessionId,
    bool polyglot = false,
    bool voiceHint = false,
    bool consentPersistTranslation = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'targetLocale': targetLocale,
        'surface': surface,
        'polyglot': polyglot,
        'voiceHint': voiceHint,
        'consentPersistTranslation': consentPersistTranslation,
        'context': <String, dynamic>{},
        if (sourceLocale != null) 'sourceLocale': sourceLocale,
        if (sessionId != null) 'sessionId': sessionId,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisMultilingualAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisMultilingualAssistResponse(
        success: false,
        message: 'Jarvis Multilingual indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisMultilingualAssistResponse(
        success: false,
        message:
            'Impossible de joindre Live Multilingual. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisMultimodalAssistResponse> _postMultimodal(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    Map<String, dynamic> funetState = const {},
    Map<String, dynamic> context = const {},
    Map<String, dynamic> image = const {},
    Map<String, dynamic> audio = const {},
    Map<String, dynamic> video = const {},
    Map<String, dynamic> screen = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (funetState.isNotEmpty) 'funetState': funetState,
        if (context.isNotEmpty) 'context': context,
        if (image.isNotEmpty) 'image': image,
        if (audio.isNotEmpty) 'audio': audio,
        if (video.isNotEmpty) 'video': video,
        if (screen.isNotEmpty) 'screen': screen,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisMultimodalAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisMultimodalAssistResponse(
        success: false,
        message: 'Multimodal failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisMultimodalAssistResponse(
        success: false,
        message:
            'Impossible de joindre Multimodal Perception. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisOptimizeAssistResponse> _postOptimize(
    String path, {
    required String userId,
    String text = '',
    String capability = 'intent',
    String profile = 'BALANCED',
    String quality = 'Normal',
    bool privacyLocal = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'capability': capability,
        'profile': profile,
        'quality': quality,
        'privacyLocal': privacyLocal,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisOptimizeAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisOptimizeAssistResponse(
        success: false,
        message: 'Optimize failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisOptimizeAssistResponse(
        success: false,
        message:
            'Impossible de joindre Resource Optimization. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisOrchestrateResponse> _postOrchestrate(
    String path, {
    required String userId,
    String text = '',
    String? sessionId,
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (sessionId != null) 'sessionId': sessionId,
        'context': context,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisOrchestrateResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisOrchestrateResponse(
        success: false,
        message: 'Orchestrate failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisOrchestrateResponse(
        success: false,
        message:
            'Impossible de joindre l\'orchestrateur. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisPredictionAssistResponse> _postPrediction(
    String path, {
    required String userId,
    String text = '',
    String? lastAction,
    String? screen,
    String? suggestionId,
    String? actionHint,
    bool? accepted,
    bool? enabled,
    String? frequency,
    bool? quiet,
    bool force = false,
    String? activity,
    String? action,
    Map<String, dynamic> context = const {},
    bool consentStore = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (lastAction != null) 'lastAction': lastAction,
        if (screen != null) 'screen': screen,
        if (suggestionId != null) 'suggestionId': suggestionId,
        if (actionHint != null) 'actionHint': actionHint,
        if (accepted != null) 'accepted': accepted,
        if (enabled != null) 'enabled': enabled,
        if (frequency != null) 'frequency': frequency,
        if (quiet != null) 'quiet': quiet,
        'force': force,
        if (activity != null) 'activity': activity,
        if (action != null) 'action': action,
        'context': context,
        'consentStore': consentStore,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisPredictionAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisPredictionAssistResponse(
        success: false,
        message: 'Prediction failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisPredictionAssistResponse(
        success: false,
        message:
            'Impossible de joindre Command Prediction. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisPredictiveAssistResponse> _postPredictive(
    String path, {
    required String userId,
    String text = '',
    String? screen,
    Map<String, dynamic> context = const {},
    Map<String, dynamic> funetState = const {},
    bool force = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (screen != null) 'screen': screen,
        if (context.isNotEmpty) 'context': context,
        if (funetState.isNotEmpty) 'funetState': funetState,
        'force': force,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisPredictiveAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisPredictiveAssistResponse(
        success: false,
        message: 'Predictive failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisPredictiveAssistResponse(
        success: false,
        message:
            'Impossible de joindre Predictive Intelligence. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisProactiveAssistResponse> _postProactive(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    Map<String, dynamic> funetState = const {},
    Map<String, dynamic> context = const {},
    Map<String, dynamic> event = const {},
    List<dynamic> events = const [],
    Map<String, dynamic> prefs = const {},
    String? decisionId,
    String feedback = '',
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (funetState.isNotEmpty) 'funetState': funetState,
        if (context.isNotEmpty) 'context': context,
        if (event.isNotEmpty) 'event': event,
        if (events.isNotEmpty) 'events': events,
        if (prefs.isNotEmpty) 'prefs': prefs,
        if (decisionId != null) 'decisionId': decisionId,
        if (feedback.isNotEmpty) 'feedback': feedback,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisProactiveAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisProactiveAssistResponse(
        success: false,
        message: 'Proactive failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisProactiveAssistResponse(
        success: false,
        message:
            'Impossible de joindre Proactive Intelligence. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisRelationalAssistResponse> _postRelational(
    String path, {
    required String userId,
    String text = '',
    String? fromId,
    String? toId,
    String? relationType,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (fromId != null) 'fromId': fromId,
        if (toId != null) 'toId': toId,
        if (relationType != null) 'relationType': relationType,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisRelationalAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisRelationalAssistResponse(
        success: false,
        message: 'Relational understanding failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisRelationalAssistResponse(
        success: false,
        message:
            'Impossible de joindre Relational Understanding. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisRepresentativeAssistResponse> _postRepresentative(
    String path, {
    required String userId,
    String action = 'propose',
    String? taskId,
    String? permissionKey,
    String title = '',
    String description = '',
    String question = '',
    String surface = 'me',
    bool autoExecute = false,
    bool userConfirmed = false,
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'action': action,
        'taskId': taskId,
        'permissionKey': permissionKey,
        'title': title,
        'description': description,
        'question': question,
        'surface': surface,
        'autoExecute': autoExecute,
        'userConfirmed': userConfirmed,
        'context': context,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisRepresentativeAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisRepresentativeAssistResponse(
        success: false,
        message:
            'Jarvis AI Representative indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisRepresentativeAssistResponse(
        success: false,
        message:
            'Impossible de joindre AI Representative. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisResearchAssistResponse> _postResearch(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    bool offline = false,
    bool allowWeb = true,
    bool force = false,
    List<dynamic> sources = const [],
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        'offline': offline,
        'allowWeb': allowWeb,
        'force': force,
        if (sources.isNotEmpty) 'sources': sources,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisResearchAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisResearchAssistResponse(
        success: false,
        message: 'Research failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisResearchAssistResponse(
        success: false,
        message:
            'Impossible de joindre Research Intelligence. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisResilienceAssistResponse> _postResilience(
    String path, {
    required String userId,
    String text = '',
    String? component,
    String? dependency,
    String? operation,
    String? operationId,
    String? action,
    String? event,
    bool allowExternal = false,
    bool consentExternal = false,
    Map<String, dynamic> hostState = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (component != null) 'component': component,
        if (dependency != null) 'dependency': dependency,
        if (operation != null) 'operation': operation,
        if (operationId != null) 'operationId': operationId,
        if (action != null) 'action': action,
        if (event != null) 'event': event,
        'allowExternal': allowExternal,
        'consentExternal': consentExternal,
        if (hostState.isNotEmpty) 'hostState': hostState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisResilienceAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisResilienceAssistResponse(
        success: false,
        message: 'Resilience failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisResilienceAssistResponse(
        success: false,
        message:
            'Impossible de joindre Resilience. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisScenarioSimulationAssistResponse> _postScenarioSimulation(
    String path, {
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
    Map<String, dynamic>? preferences,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (funetState != null) 'funetState': funetState,
        if (preferences != null) 'preferences': preferences,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisScenarioSimulationAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisScenarioSimulationAssistResponse(
        success: false,
        message: 'Scenario simulation failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisScenarioSimulationAssistResponse(
        success: false,
        message:
            'Impossible de joindre Scenario Simulation. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisSelfHealingAssistResponse> _postSelfHealing(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    int? port,
    double? freePct,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (port != null) 'port': port,
        if (freePct != null) 'freePct': freePct,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisSelfHealingAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisSelfHealingAssistResponse(
        success: false,
        message: 'Self-healing failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisSelfHealingAssistResponse(
        success: false,
        message:
            'Impossible de joindre Self-Healing Intelligence. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisSemanticAssistResponse> _postSemantic(
    String path, {
    required String userId,
    String text = '',
    String? conceptId,
    String locale = 'fr',
    int limit = 5,
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (conceptId != null) 'conceptId': conceptId,
        'locale': locale,
        'limit': limit,
        'context': context,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisSemanticAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisSemanticAssistResponse(
        success: false,
        message: 'Semantic failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisSemanticAssistResponse(
        success: false,
        message:
            'Impossible de joindre Semantic Knowledge. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisSimulationAssistResponse> _postSimulation(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    String? runId,
    Map<String, dynamic>? funetState,
    bool explicitExecute = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (runId != null) 'runId': runId,
        if (funetState != null) 'funetState': funetState,
        'explicitExecute': explicitExecute,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisSimulationAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisSimulationAssistResponse(
        success: false,
        message: 'Simulation failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisSimulationAssistResponse(
        success: false,
        message:
            'Impossible de joindre Simulation Intelligence. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisSituationalAssistResponse> _postSituational(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    String window = 'immediate',
    Map<String, dynamic> funetState = const {},
    Map<String, dynamic> context = const {},
    Map<String, dynamic> event = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        'window': window,
        if (funetState.isNotEmpty) 'funetState': funetState,
        if (context.isNotEmpty) 'context': context,
        if (event.isNotEmpty) 'event': event,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisSituationalAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisSituationalAssistResponse(
        success: false,
        message: 'Situational failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisSituationalAssistResponse(
        success: false,
        message: 'Impossible de joindre Situational Awareness. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisSituationalReasoningAssistResponse> _postSituationalReasoning(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisSituationalReasoningAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisSituationalReasoningAssistResponse(
        success: false,
        message: 'Situational reasoning failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisSituationalReasoningAssistResponse(
        success: false,
        message:
            'Impossible de joindre Situational Reasoning. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisSocialAssistResponse> _postSocial(
    String path, {
    required String userId,
    String question = '',
    String surface = 'home',
    List<String> interests = const [],
    List<String> recentTopics = const [],
    List<Map<String, dynamic>> publicSignals = const [],
    List<Map<String, dynamic>> notificationHints = const [],
    bool consentPersonalize = false,
    Map<String, dynamic>? context,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'question': question,
        'surface': surface,
        'interests': interests,
        'recentTopics': recentTopics,
        'publicSignals': publicSignals,
        'notificationHints': notificationHints,
        'consentPersonalize': consentPersonalize,
        'context': context ?? <String, dynamic>{},
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisSocialAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisSocialAssistResponse(
        success: false,
        message: 'Jarvis Social indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisSocialAssistResponse(
        success: false,
        message:
            'Impossible de joindre Social Intelligence. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisStrategicPlanningAssistResponse> _postStrategicPlanning(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    bool force = false,
    List<dynamic>? options,
    Map<String, dynamic>? funetState,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        'force': force,
        if (options != null) 'options': options,
        if (funetState != null) 'funetState': funetState,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisStrategicPlanningAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisStrategicPlanningAssistResponse(
        success: false,
        message: 'Strategic planning failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisStrategicPlanningAssistResponse(
        success: false,
        message:
            'Impossible de joindre Strategic Planning. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisTrustSafetyAssistResponse> _postTrust(
    String path, {
    required String userId,
    String text = '',
    String eventType = 'content',
    String surface = 'post',
    String mediaType = 'text',
    List<String> mediaHints = const [],
    List<Map<String, dynamic>> signals = const [],
    bool consentAnalyze = true,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'eventType': eventType,
        'surface': surface,
        'mediaType': mediaType,
        'mediaHints': mediaHints,
        'signals': signals,
        'consentAnalyze': consentAnalyze,
        'context': <String, dynamic>{},
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisTrustSafetyAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisTrustSafetyAssistResponse(
        success: false,
        message: 'Jarvis Trust & Safety indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisTrustSafetyAssistResponse(
        success: false,
        message:
            'Impossible de joindre Trust & Safety. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisUnderstandingAssistResponse> _postUnderstanding(
    String path, {
    required String userId,
    String text = '',
    String source = 'funet_voice',
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'source': source,
        'context': context,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisUnderstandingAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisUnderstandingAssistResponse(
        success: false,
        message:
            'Jarvis Understanding indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisUnderstandingAssistResponse(
        success: false,
        message:
            'Impossible de joindre Understanding. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisUnderstandingFusionResponse> _postUnderstandingFusion(
    String path, {
    required String userId,
    String text = '',
    Map<String, dynamic> context = const {},
    Map<String, dynamic> funetState = const {},
    bool explain = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        if (context.isNotEmpty) 'context': context,
        if (funetState.isNotEmpty) 'funetState': funetState,
        'explain': explain,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisUnderstandingFusionResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisUnderstandingFusionResponse(
        success: false,
        message: 'Understanding fusion failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisUnderstandingFusionResponse(
        success: false,
        message:
            'Impossible de joindre Understanding Fusion. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisUniversalResearchAssistResponse> _postUniversalResearch(
    String path, {
    required String userId,
    String text = '',
    bool offline = false,
    List<Map<String, dynamic>>? sources,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'offline': offline,
        if (sources != null) 'sources': sources,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisUniversalResearchAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisUniversalResearchAssistResponse(
        success: false,
        message: 'Universal research failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisUniversalResearchAssistResponse(
        success: false,
        message: 'Impossible de joindre Universal Research. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisUserModelAssistResponse> _postUserModel(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    Map<String, dynamic> funetState = const {},
    Map<String, dynamic> context = const {},
    String? key,
    Object? value,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (funetState.isNotEmpty) 'funetState': funetState,
        if (context.isNotEmpty) 'context': context,
        if (key != null) 'key': key,
        if (value != null) 'value': value,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisUserModelAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisUserModelAssistResponse(
        success: false,
        message: 'UserModel failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisUserModelAssistResponse(
        success: false,
        message: 'Impossible de joindre User Modeling. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisVisionAssistResponse> _postVision(
    String path, {
    required String userId,
    String question = '',
    String surface = 'post',
    String mediaType = 'image',
    List<String> mediaHints = const [],
    bool consentAnalyze = true,
    bool accessibilityMode = false,
    Map<String, dynamic>? context,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'question': question,
        'surface': surface,
        'mediaType': mediaType,
        'mediaHints': mediaHints,
        'consentAnalyze': consentAnalyze,
        'accessibilityMode': accessibilityMode,
        'context': context ?? <String, dynamic>{},
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 12));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisVisionAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisVisionAssistResponse(
        success: false,
        message: 'Jarvis Vision indisponible (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisVisionAssistResponse(
        success: false,
        message:
            'Impossible de joindre Vision & Accessibility. Vérifiez le serveur JARVIS.',
      );
    }
  }

  Future<JarvisWorldModelAssistResponse> _postWorldModel(
    String path, {
    required String userId,
    String text = '',
    String scope = 'private',
    Map<String, dynamic> funetState = const {},
    Map<String, dynamic> context = const {},
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'scope': scope,
        if (funetState.isNotEmpty) 'funetState': funetState,
        if (context.isNotEmpty) 'context': context,
      };
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisWorldModelAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisWorldModelAssistResponse(
        success: false,
        message: 'World model failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisWorldModelAssistResponse(
        success: false,
        message: 'Impossible de joindre World Model. Vérifiez JARVIS.',
      );
    }
  }

  Future<JarvisAnticipationAssistResponse> anticipationAssist({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) =>
      _postAnticipation(
        '/v1/jarvis/anticipation/assist',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisAnticipationAssistResponse> anticipationPredict({
    required String userId,
    String text = '',
    bool deep = false,
    Map<String, dynamic>? funetState,
  }) =>
      _postAnticipation(
        '/v1/jarvis/anticipation/predict',
        userId: userId,
        text: text,
        deep: deep,
        funetState: funetState,
      );

  Future<JarvisAnticipationAssistResponse> anticipationRisks({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) =>
      _postAnticipation(
        '/v1/jarvis/anticipation/risks',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisAnticipationAssistResponse> anticipationStatus({
    required String userId,
  }) =>
      _postAnticipation(
        '/v1/jarvis/anticipation/status',
        userId: userId,
      );

  Future<JarvisCausalReasoningAssistResponse> causalReasoningAnalyze({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) =>
      _postCausalReasoning(
        '/v1/jarvis/causal-reasoning/analyze',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisCausalReasoningAssistResponse> causalReasoningAssist({
    required String userId,
    String text = '',
    List<dynamic>? options,
  }) =>
      _postCausalReasoning(
        '/v1/jarvis/causal-reasoning/assist',
        userId: userId,
        text: text,
        options: options,
      );

  Future<JarvisCausalReasoningAssistResponse> causalReasoningStatus({
    required String userId,
  }) =>
      _postCausalReasoning(
        '/v1/jarvis/causal-reasoning/status',
        userId: userId,
      );

  Future<JarvisCausalReasoningAssistResponse> causalReasoningWhatIf({
    required String userId,
    String text = '',
    String? action,
  }) =>
      _postCausalReasoning(
        '/v1/jarvis/causal-reasoning/what-if',
        userId: userId,
        text: text,
        action: action,
      );

  Future<Map<String, dynamic>?> checkWakeWord({
    String? userId,
    required String text,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/voice/wake'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              if (userId != null) 'userId': userId,
              'text': text,
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<JarvisCorrectionAssistResponse> correctionAssist({
    required String userId,
    required String text,
    String kind = 'general',
    Map<String, dynamic> context = const {},
  }) =>
      _postCorrection(
        '/v1/jarvis/correction/assist',
        userId: userId,
        text: text,
        kind: kind,
        context: context,
      );

  Future<JarvisCorrectionAssistResponse> correctionDetect({
    required String userId,
    String text = '',
    String kind = 'general',
    String? actionId,
    bool? success,
    String? errorCode,
    double? confidence,
  }) =>
      _postCorrection(
        '/v1/jarvis/correction/detect',
        userId: userId,
        text: text,
        kind: kind,
        actionId: actionId,
        success: success,
        errorCode: errorCode,
        confidence: confidence,
      );

  Future<JarvisCorrectionAssistResponse> correctionDiagnose({
    required String userId,
  }) =>
      _postCorrection(
        '/v1/jarvis/correction/diagnose',
        userId: userId,
      );

  Future<JarvisCorrectionAssistResponse> correctionFeedback({
    required String userId,
    required String text,
    bool consentStore = false,
  }) =>
      _postCorrection(
        '/v1/jarvis/correction/feedback',
        userId: userId,
        text: text,
        kind: 'feedback',
        consentStore: consentStore,
      );

  Future<JarvisCorrectionAssistResponse> correctionRecover({
    required String userId,
    required String actionId,
    String? errorCode,
    String? detail,
  }) =>
      _postCorrection(
        '/v1/jarvis/correction/recover',
        userId: userId,
        actionId: actionId,
        errorCode: errorCode,
        detail: detail,
      );

  Future<JarvisCreativeAssistResponse> creativeAssist({
    required String userId,
    String text = '',
  }) =>
      _postCreative(
        '/v1/jarvis/creative/assist',
        userId: userId,
        text: text,
      );

  Future<JarvisCreativeAssistResponse> creativeGenerate({
    required String userId,
    String text = '',
  }) =>
      _postCreative(
        '/v1/jarvis/creative/generate',
        userId: userId,
        text: text,
      );

  Future<JarvisCreativeAssistResponse> creativeStatus({
    required String userId,
  }) =>
      _postCreative('/v1/jarvis/creative/status', userId: userId);

  Future<JarvisCreativeAssistResponse> creativeVariants({
    required String userId,
    String text = '',
    int count = 3,
  }) =>
      _postCreative(
        '/v1/jarvis/creative/variants',
        userId: userId,
        text: text,
        count: count,
      );

  Future<JarvisCreatorAssistResponse> creatorAnalyze({
    required String userId,
    required String text,
    String mediaType = 'text',
    List<String> mediaHints = const [],
    String surface = 'post',
    String? style,
  }) =>
      _postCreator(
        '/v1/jarvis/creator/analyze',
        userId: userId,
        text: text,
        mediaType: mediaType,
        mediaHints: mediaHints,
        surface: surface,
        style: style,
      );

  Future<JarvisCreatorAssistResponse> creatorCaption({
    required String userId,
    required String text,
    String mediaType = 'text',
    List<String> mediaHints = const [],
    String surface = 'post',
    String? style,
  }) =>
      _postCreator(
        '/v1/jarvis/creator/caption',
        userId: userId,
        text: text,
        mediaType: mediaType,
        mediaHints: mediaHints,
        surface: surface,
        style: style,
      );

  Future<bool> creatorFeedback({
    required String userId,
    required String kind,
    required bool accepted,
    String? suggestion,
    String? style,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/creator/feedback'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'kind': kind,
              'accepted': accepted,
              if (suggestion != null) 'suggestion': suggestion,
              if (style != null) 'style': style,
            }),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisCreatorAssistResponse> creatorHashtags({
    required String userId,
    required String text,
    String mediaType = 'text',
    List<String> mediaHints = const [],
    String surface = 'post',
  }) =>
      _postCreator(
        '/v1/jarvis/creator/hashtags',
        userId: userId,
        text: text,
        mediaType: mediaType,
        mediaHints: mediaHints,
        surface: surface,
      );

  Future<JarvisCreatorAssistResponse> creatorPublishAssist({
    required String userId,
    required String text,
    String mediaType = 'text',
    List<String> mediaHints = const [],
    String surface = 'post',
    String? style,
  }) =>
      _postCreator(
        '/v1/jarvis/creator/publish-assist',
        userId: userId,
        text: text,
        mediaType: mediaType,
        mediaHints: mediaHints,
        surface: surface,
        style: style,
      );

  Future<JarvisCreatorAssistResponse> creatorQuality({
    required String userId,
    required String text,
    String mediaType = 'text',
    List<String> mediaHints = const [],
    String surface = 'post',
  }) =>
      _postCreator(
        '/v1/jarvis/creator/quality',
        userId: userId,
        text: text,
        mediaType: mediaType,
        mediaHints: mediaHints,
        surface: surface,
      );

  Future<JarvisCreatorAssistResponse> creatorTitle({
    required String userId,
    required String text,
    String mediaType = 'text',
    List<String> mediaHints = const [],
    String surface = 'post',
  }) =>
      _postCreator(
        '/v1/jarvis/creator/title',
        userId: userId,
        text: text,
        mediaType: mediaType,
        mediaHints: mediaHints,
        surface: surface,
      );

  Future<JarvisDecisionAssistResponse> decisionAssist({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) =>
      _postDecision(
        '/v1/jarvis/decision/assist',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisDecisionAssistResponse> decisionChoose({
    required String userId,
    required String optionId,
    String text = '',
    bool consentStore = false,
    Map<String, dynamic> context = const {},
  }) =>
      _postDecision(
        '/v1/jarvis/decision/choose',
        userId: userId,
        text: text,
        optionId: optionId,
        consentStore: consentStore,
        context: context,
      );

  Future<JarvisDecisionAssistResponse> decisionExplain({
    required String userId,
    required String text,
    String? optionId,
    Map<String, dynamic> context = const {},
  }) =>
      _postDecision(
        '/v1/jarvis/decision/explain',
        userId: userId,
        text: text,
        optionId: optionId,
        context: context,
      );

  Future<JarvisDecisionAssistResponse> decisionFeedback({
    required String userId,
    required String text,
    bool consentStore = false,
  }) =>
      _postDecision(
        '/v1/jarvis/decision/feedback',
        userId: userId,
        text: text,
        consentStore: consentStore,
      );

  Future<JarvisDecisionAssistResponse> decisionOptions({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) =>
      _postDecision(
        '/v1/jarvis/decision/options',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisDecisionAssistResponse> decisionRecommend({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) =>
      _postDecision(
        '/v1/jarvis/decision/recommend',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisDeepReasoningAssistResponse> deepReasoningAssist({
    required String userId,
    String text = '',
  }) =>
      _postDeepReasoning(
        '/v1/jarvis/deep-reasoning/assist',
        userId: userId,
        text: text,
      );

  Future<JarvisDeepReasoningAssistResponse> deepReasoningReason({
    required String userId,
    String text = '',
    String scope = 'private',
    String? depth,
    Map<String, dynamic> context = const {},
    Map<String, dynamic> funetState = const {},
  }) =>
      _postDeepReasoning(
        '/v1/jarvis/deep-reasoning/reason',
        userId: userId,
        text: text,
        scope: scope,
        depth: depth,
        context: context,
        funetState: funetState,
      );

  Future<JarvisDeepReasoningAssistResponse> deepReasoningStatus({
    required String userId,
  }) =>
      _postDeepReasoning('/v1/jarvis/deep-reasoning/status', userId: userId);

  Future<JarvisDeepReasoningAssistResponse> deepReasoningWhatIf({
    required String userId,
    String text = '',
  }) =>
      _postDeepReasoning(
        '/v1/jarvis/deep-reasoning/what-if',
        userId: userId,
        text: text,
      );

  Future<bool> deleteMemory({required String userId}) async {
    try {
      final response = await http
          .delete(_uri('/v1/jarvis/memory/$userId'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisDistributedAssistResponse> distributedAssist({
    required String userId,
    String text = '',
  }) =>
      _postDistributed(
        '/v1/jarvis/distributed/assist',
        userId: userId,
        text: text,
      );

  Future<JarvisDistributedAssistResponse> distributedContinuity({
    required String userId,
    String text = '',
    String? sessionId,
    Map<String, dynamic>? funetState,
  }) =>
      _postDistributed(
        '/v1/jarvis/distributed/continuity',
        userId: userId,
        text: text,
        sessionId: sessionId,
        funetState: funetState,
      );

  Future<JarvisDistributedAssistResponse> distributedReconnect({
    required String userId,
    String? sessionId,
  }) =>
      _postDistributed(
        '/v1/jarvis/distributed/reconnect',
        userId: userId,
        sessionId: sessionId,
      );

  Future<JarvisDistributedAssistResponse> distributedStatus({
    required String userId,
  }) =>
      _postDistributed('/v1/jarvis/distributed/status', userId: userId);

  Future<JarvisEvolutionAssistResponse> evolutionAssist({
    required String userId,
    String text = '',
    String capability = 'action',
  }) =>
      _postEvolution(
        '/v1/jarvis/evolution/assist',
        userId: userId,
        text: text,
        capability: capability,
      );

  Future<JarvisEvolutionAssistResponse> evolutionPropose({
    required String userId,
    String text = '',
    String capability = 'action',
  }) =>
      _postEvolution(
        '/v1/jarvis/evolution/propose',
        userId: userId,
        text: text,
        capability: capability,
      );

  Future<JarvisEvolutionAssistResponse> evolutionReport({
    required String userId,
  }) =>
      _postEvolution('/v1/jarvis/evolution/report', userId: userId);

  Future<JarvisEvolutionAssistResponse> evolutionStatus({
    required String userId,
  }) =>
      _postEvolution('/v1/jarvis/evolution/status', userId: userId);

  Future<List<Map<String, dynamic>>> fetchActionCatalog({
    String? category,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/actions/catalog'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              if (category != null) 'category': category,
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          return decoded
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
        if (decoded is Map && decoded['items'] is List) {
          return (decoded['items'] as List)
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      }
    } catch (_) {}
    return const [];
  }

  Future<bool> forgetMemoryItem({
    required String userId,
    required String itemId,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/memory/$userId/forget'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'itemId': itemId}),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisFusionAssistResponse> fusionAssist({
    required String userId,
    required String question,
    String sessionId = '',
    String mode = 'video',
    String phase = 'live',
    List<Map<String, dynamic>> participants = const [],
    int durationSeconds = 0,
  }) =>
      _postFusion(
        '/v1/jarvis/fusion/assist',
        userId: userId,
        sessionId: sessionId,
        mode: mode,
        phase: phase,
        participants: participants,
        durationSeconds: durationSeconds,
        question: question,
      );

  Future<JarvisFusionAssistResponse> fusionCollaborate({
    required String userId,
    String sessionId = '',
    String mode = 'video',
    String phase = 'live',
    List<Map<String, dynamic>> participants = const [],
    String question = '',
  }) =>
      _postFusion(
        '/v1/jarvis/fusion/collaborate',
        userId: userId,
        sessionId: sessionId,
        mode: mode,
        phase: phase,
        participants: participants,
        question: question,
      );

  Future<JarvisFusionAssistResponse> fusionSessionAnalyze({
    required String userId,
    String sessionId = '',
    String mode = 'video',
    String phase = 'live',
    List<Map<String, dynamic>> participants = const [],
    int durationSeconds = 0,
  }) =>
      _postFusion(
        '/v1/jarvis/fusion/session/analyze',
        userId: userId,
        sessionId: sessionId,
        mode: mode,
        phase: phase,
        participants: participants,
        durationSeconds: durationSeconds,
      );

  Future<JarvisFusionAssistResponse> fusionSummary({
    required String userId,
    String sessionId = '',
    String mode = 'video',
    List<Map<String, dynamic>> participants = const [],
    int durationSeconds = 0,
    List<String> highlights = const [],
    bool consentPersist = false,
  }) =>
      _postFusion(
        '/v1/jarvis/fusion/summary',
        userId: userId,
        sessionId: sessionId,
        mode: mode,
        phase: 'ended',
        participants: participants,
        durationSeconds: durationSeconds,
        highlights: highlights,
        consentPersist: consentPersist,
      );

  Future<Map<String, dynamic>?> getMemoryContext({
    required String userId,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/memory/context'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'userId': userId}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> getVoiceSession({
    required String userId,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/voice/session'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'userId': userId}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<JarvisGoalsAssistResponse> goalsAssist({
    required String userId,
    required String question,
    String? goalId,
  }) =>
      _postGoals(
        '/v1/jarvis/goals/assist',
        userId: userId,
        goalId: goalId,
        question: question,
      );

  Future<JarvisGoalsAssistResponse> goalsConflicts({required String userId}) =>
      _postGoals('/v1/jarvis/goals/conflicts', userId: userId);

  Future<JarvisGoalsAssistResponse> goalsDelete({
    required String userId,
    required String goalId,
  }) =>
      _postGoals(
        '/v1/jarvis/goals/delete',
        userId: userId,
        goalId: goalId,
      );

  Future<bool> goalsFeedback({
    required String userId,
    required String kind,
    required bool accepted,
    String? suggestion,
    String? goalId,
    bool consentPersonalize = false,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/goals/feedback'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'kind': kind,
              'accepted': accepted,
              if (suggestion != null) 'suggestion': suggestion,
              if (goalId != null) 'goalId': goalId,
              'consentPersonalize': consentPersonalize,
            }),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisGoalsAssistResponse> goalsList({required String userId}) =>
      _postGoals('/v1/jarvis/goals/list', userId: userId);

  Future<JarvisGoalsAssistResponse> goalsPlan({
    required String userId,
    required String title,
    String description = '',
  }) =>
      _postGoals(
        '/v1/jarvis/goals/plan',
        userId: userId,
        title: title,
        description: description,
      );

  Future<JarvisGoalsAssistResponse> goalsProgress({
    required String userId,
    String? goalId,
  }) =>
      _postGoals(
        '/v1/jarvis/goals/progress',
        userId: userId,
        goalId: goalId,
      );

  Future<JarvisGoalsAssistResponse> goalsRunAdvance({
    required String userId,
    String? runId,
    bool confirm = false,
    bool forceFail = false,
    Map<String, dynamic>? hostResult,
  }) =>
      _postGoals(
        '/v1/jarvis/goals/run/advance',
        userId: userId,
        runId: runId,
        confirm: confirm,
        forceFail: forceFail,
        hostResult: hostResult,
      );

  Future<JarvisGoalsAssistResponse> goalsRunInterrupt({
    required String userId,
    String? runId,
  }) =>
      _postGoals(
        '/v1/jarvis/goals/run/interrupt',
        userId: userId,
        runId: runId,
      );

  Future<JarvisGoalsAssistResponse> goalsRunPause({
    required String userId,
    String? runId,
  }) =>
      _postGoals(
        '/v1/jarvis/goals/run/pause',
        userId: userId,
        runId: runId,
      );

  Future<JarvisGoalsAssistResponse> goalsRunRecover({
    required String userId,
    String? runId,
    bool confirmReplan = false,
  }) =>
      _postGoals(
        '/v1/jarvis/goals/run/recover',
        userId: userId,
        runId: runId,
        confirmReplan: confirmReplan,
      );

  Future<JarvisGoalsAssistResponse> goalsRunResume({
    required String userId,
    String? runId,
  }) =>
      _postGoals(
        '/v1/jarvis/goals/run/resume',
        userId: userId,
        runId: runId,
      );

  Future<JarvisGoalsAssistResponse> goalsRunStart({
    required String userId,
    required String title,
    String description = '',
    List<Map<String, dynamic>> steps = const [],
    bool force = false,
    Map<String, dynamic>? context,
  }) =>
      _postGoals(
        '/v1/jarvis/goals/run/start',
        userId: userId,
        title: title,
        description: description,
        steps: steps,
        force: force,
        context: context,
      );

  Future<JarvisGoalsAssistResponse> goalsRunStatus({
    required String userId,
    String? runId,
  }) =>
      _postGoals(
        '/v1/jarvis/goals/run/status',
        userId: userId,
        runId: runId,
      );

  Future<JarvisGoalsAssistResponse> goalsSuggest({required String userId}) =>
      _postGoals('/v1/jarvis/goals/suggest', userId: userId);

  Future<JarvisGoalsAssistResponse> goalsUnderstand({
    required String userId,
    required String title,
    String description = '',
    Map<String, dynamic>? context,
  }) =>
      _postGoals(
        '/v1/jarvis/goals/understand',
        userId: userId,
        title: title,
        description: description,
        context: context,
      );

  Future<JarvisGoalsAssistResponse> goalsUpsert({
    required String userId,
    String? goalId,
    required String title,
    String description = '',
    String priority = 'medium',
    List<Map<String, dynamic>> steps = const [],
    String visibility = 'private',
    bool consentStore = true,
  }) =>
      _postGoals(
        '/v1/jarvis/goals/upsert',
        userId: userId,
        goalId: goalId,
        title: title,
        description: description,
        priority: priority,
        steps: steps,
        visibility: visibility,
        consentStore: consentStore,
      );

  Future<JarvisGoalsAssistResponse> goalsValidate({
    required String userId,
    String title = '',
    String description = '',
    List<Map<String, dynamic>> steps = const [],
  }) =>
      _postGoals(
        '/v1/jarvis/goals/validate',
        userId: userId,
        title: title,
        description: description,
        steps: steps,
      );

  Future<JarvisHealthAssistResponse> healthAssist({
    required String userId,
    String text = '',
  }) =>
      _postHealth(
        '/v1/jarvis/health/assist',
        userId: userId,
        text: text,
      );

  Future<JarvisHealthAssistResponse> healthExplain({
    required String userId,
    bool developer = false,
  }) =>
      _postHealth(
        '/v1/jarvis/health/explain',
        userId: userId,
        developer: developer,
      );

  Future<JarvisHealthAssistResponse> healthFunet({
    required String userId,
    String? status,
    double? latencyMs,
  }) =>
      _postHealth(
        '/v1/jarvis/health/funet',
        userId: userId,
        status: status,
        latencyMs: latencyMs,
      );

  Future<JarvisHealthAssistResponse> healthHeartbeat({
    required String userId,
  }) =>
      _postHealth('/v1/jarvis/health/heartbeat', userId: userId);

  Future<JarvisHealthAssistResponse> healthStatus({
    required String userId,
  }) =>
      _postHealth('/v1/jarvis/health/status', userId: userId);

  Future<JarvisIntentAssistResponse> intentAssist({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) =>
      _postIntent(
        '/v1/jarvis/intent/assist',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisIntentAssistResponse> intentClassify({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) =>
      _postIntent(
        '/v1/jarvis/intent/classify',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisIntentAssistResponse> intentLearn({
    required String userId,
    required String alias,
    required String target,
    bool consentStore = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'alias': alias,
        'target': target,
        'consentStore': consentStore,
        'text': '',
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/intent/learn'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisIntentAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisIntentAssistResponse(
        success: false,
        message: 'Intent learn failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisIntentAssistResponse(
        success: false,
        message: 'Impossible de joindre Intent.',
      );
    }
  }

  Future<JarvisIntentAssistResponse> intentResolve({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) =>
      _postIntent(
        '/v1/jarvis/intent/resolve',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisKnowledgeGraphAssistResponse> knowledgeGraphAssist({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) =>
      _postKnowledgeGraph(
        '/v1/jarvis/knowledge-graph/assist',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisKnowledgeGraphAssistResponse> knowledgeGraphContext({
    required String userId,
    String? focus,
    Map<String, dynamic>? funetState,
  }) =>
      _postKnowledgeGraph(
        '/v1/jarvis/knowledge-graph/context-graph',
        userId: userId,
        focus: focus,
        funetState: funetState,
      );

  Future<JarvisKnowledgeGraphAssistResponse> knowledgeGraphQuery({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) =>
      _postKnowledgeGraph(
        '/v1/jarvis/knowledge-graph/query',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisKnowledgeGraphAssistResponse> knowledgeGraphStatus({
    required String userId,
  }) =>
      _postKnowledgeGraph(
        '/v1/jarvis/knowledge-graph/status',
        userId: userId,
      );

  Future<JarvisKnowledgeSynthesisAssistResponse> knowledgeSynthesisAssist({
    required String userId,
    String text = '',
    List<dynamic>? options,
  }) =>
      _postKnowledgeSynthesis(
        '/v1/jarvis/knowledge-synthesis/assist',
        userId: userId,
        text: text,
        options: options,
      );

  Future<JarvisKnowledgeSynthesisAssistResponse> knowledgeSynthesisRecommend({
    required String userId,
    String text = '',
  }) =>
      _postKnowledgeSynthesis(
        '/v1/jarvis/knowledge-synthesis/recommend',
        userId: userId,
        text: text,
      );

  Future<JarvisKnowledgeSynthesisAssistResponse> knowledgeSynthesisStatus({
    required String userId,
  }) =>
      _postKnowledgeSynthesis(
        '/v1/jarvis/knowledge-synthesis/status',
        userId: userId,
      );

  Future<JarvisKnowledgeSynthesisAssistResponse> knowledgeSynthesisSynthesize({
    required String userId,
    String text = '',
    String? depth,
    bool offline = false,
  }) =>
      _postKnowledgeSynthesis(
        '/v1/jarvis/knowledge-synthesis/synthesize',
        userId: userId,
        text: text,
        depth: depth,
        offline: offline,
      );

  Future<JarvisLearningAssistResponse> learningApply({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) =>
      _postLearning(
        '/v1/jarvis/learning/apply',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisLearningAssistResponse> learningAssist({
    required String userId,
    String text = '',
    Map<String, dynamic> context = const {},
    bool consentStore = false,
  }) =>
      _postLearning(
        '/v1/jarvis/learning/assist',
        userId: userId,
        text: text,
        context: context,
        consentStore: consentStore,
      );

  Future<JarvisLearningAssistResponse> learningConflicts({
    required String userId,
  }) =>
      _postLearning('/v1/jarvis/learning/conflicts', userId: userId);

  Future<JarvisLearningAssistResponse> learningExplain({
    required String userId,
    String? entryId,
  }) =>
      _postLearning(
        '/v1/jarvis/learning/explain',
        userId: userId,
        entryId: entryId,
      );

  Future<JarvisLearningAssistResponse> learningExplicit({
    required String userId,
    required String text,
    bool consentStore = true,
    bool temporary = false,
    Map<String, dynamic> context = const {},
  }) =>
      _postLearning(
        '/v1/jarvis/learning/explicit',
        userId: userId,
        text: text,
        consentStore: consentStore,
        temporary: temporary,
        context: context,
      );

  Future<JarvisLearningAssistResponse> learningForget({
    required String userId,
    String? entryId,
    String? prefKey,
    bool consentStore = true,
  }) =>
      _postLearning(
        '/v1/jarvis/learning/forget',
        userId: userId,
        entryId: entryId,
        prefKey: prefKey,
        consentStore: consentStore,
      );

  Future<JarvisLearningAssistResponse> learningList({
    required String userId,
  }) =>
      _postLearning('/v1/jarvis/learning/list', userId: userId);

  Future<Map<String, dynamic>?> listMemoryItems({
    required String userId,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/memory/items'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'userId': userId}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> memoryAssist({
    required String userId,
    String text = '',
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/memory/assist'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'userId': userId, 'text': text}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<JarvisMissionAssistResponse> missionAssist({
    required String userId,
    String text = '',
    String? missionId,
  }) =>
      _postMission(
        '/v1/jarvis/mission/assist',
        userId: userId,
        text: text,
        missionId: missionId,
      );

  Future<JarvisMissionOrchestrationAssistResponse> missionOrchestrationAssist({
    required String userId,
    String text = '',
    String? orchestrationId,
    bool approved = false,
    Map<String, dynamic>? funetState,
  }) =>
      _postMissionOrchestration(
        '/v1/jarvis/mission-orchestration/assist',
        userId: userId,
        text: text,
        orchestrationId: orchestrationId,
        approved: approved,
        funetState: funetState,
      );

  Future<JarvisMissionOrchestrationAssistResponse> missionOrchestrationCreate({
    required String userId,
    String text = '',
    bool approved = false,
    Map<String, dynamic>? funetState,
  }) =>
      _postMissionOrchestration(
        '/v1/jarvis/mission-orchestration/create',
        userId: userId,
        text: text,
        approved: approved,
        funetState: funetState,
      );

  Future<JarvisMissionOrchestrationAssistResponse> missionOrchestrationProgress({
    required String userId,
    required String orchestrationId,
  }) =>
      _postMissionOrchestration(
        '/v1/jarvis/mission-orchestration/progress',
        userId: userId,
        orchestrationId: orchestrationId,
      );

  Future<JarvisMissionOrchestrationAssistResponse> missionOrchestrationStatus({
    required String userId,
  }) =>
      _postMissionOrchestration(
        '/v1/jarvis/mission-orchestration/status',
        userId: userId,
      );

  Future<JarvisMissionAssistResponse> missionProgress({
    required String userId,
    required String missionId,
  }) =>
      _postMission(
        '/v1/jarvis/mission/progress',
        userId: userId,
        missionId: missionId,
      );

  Future<JarvisMissionAssistResponse> missionStart({
    required String userId,
    String text = '',
    String? missionId,
    bool approved = false,
    Map<String, dynamic> context = const {},
  }) =>
      _postMission(
        '/v1/jarvis/mission/start',
        userId: userId,
        text: text,
        missionId: missionId,
        approved: approved,
        context: context,
      );

  Future<JarvisMissionAssistResponse> missionStatus({
    required String userId,
  }) =>
      _postMission('/v1/jarvis/mission/status', userId: userId);

  Future<JarvisMultilingualAssistResponse> multilingualAssist({
    required String userId,
    required String text,
    String targetLocale = 'en',
    String surface = 'chat',
  }) =>
      _postMultilingual(
        '/v1/jarvis/multilingual/assist',
        userId: userId,
        text: text,
        targetLocale: targetLocale,
        surface: surface,
      );

  Future<JarvisMultilingualAssistResponse> multilingualDetect({
    required String userId,
    required String text,
  }) =>
      _postMultilingual(
        '/v1/jarvis/multilingual/detect',
        userId: userId,
        text: text,
      );

  Future<JarvisMultilingualAssistResponse> multilingualPolyglot({
    required String userId,
    required String text,
    String targetLocale = 'en',
    String? sessionId,
  }) =>
      _postMultilingual(
        '/v1/jarvis/multilingual/polyglot',
        userId: userId,
        text: text,
        targetLocale: targetLocale,
        sessionId: sessionId,
        polyglot: true,
        surface: 'fusion',
      );

  Future<JarvisMultilingualAssistResponse> multilingualTranslate({
    required String userId,
    required String text,
    String targetLocale = 'en',
    String? sourceLocale,
    String surface = 'chat',
  }) =>
      _postMultilingual(
        '/v1/jarvis/multilingual/translate',
        userId: userId,
        text: text,
        targetLocale: targetLocale,
        sourceLocale: sourceLocale,
        surface: surface,
      );

  Future<JarvisMultilingualAssistResponse> multilingualVoice({
    required String userId,
    required String text,
    String targetLocale = 'en',
  }) =>
      _postMultilingual(
        '/v1/jarvis/multilingual/voice',
        userId: userId,
        text: text,
        targetLocale: targetLocale,
        voiceHint: true,
        surface: 'voice',
      );

  Future<JarvisMultimodalAssistResponse> multimodalAssist({
    required String userId,
    String text = '',
    Map<String, dynamic> funetState = const {},
  }) =>
      _postMultimodal(
        '/v1/jarvis/multimodal/assist',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisMultimodalAssistResponse> multimodalResolve({
    required String userId,
    String text = '',
    Map<String, dynamic> image = const {},
    Map<String, dynamic> funetState = const {},
    Map<String, dynamic> audio = const {},
  }) =>
      _postMultimodal(
        '/v1/jarvis/multimodal/resolve',
        userId: userId,
        text: text,
        image: image,
        funetState: funetState,
        audio: audio,
      );

  Future<JarvisMultimodalAssistResponse> multimodalStatus({
    required String userId,
  }) =>
      _postMultimodal('/v1/jarvis/multimodal/status', userId: userId);

  Future<JarvisOptimizeAssistResponse> optimizeAssist({
    required String userId,
    String text = '',
  }) =>
      _postOptimize(
        '/v1/jarvis/optimize/assist',
        userId: userId,
        text: text,
      );

  Future<JarvisOptimizeAssistResponse> optimizeReport({
    required String userId,
  }) =>
      _postOptimize('/v1/jarvis/optimize/report', userId: userId);

  Future<JarvisOptimizeAssistResponse> optimizeRoute({
    required String userId,
    String text = '',
    String capability = 'intent',
    String quality = 'Normal',
    bool privacyLocal = false,
  }) =>
      _postOptimize(
        '/v1/jarvis/optimize/route',
        userId: userId,
        text: text,
        capability: capability,
        quality: quality,
        privacyLocal: privacyLocal,
      );

  Future<JarvisOptimizeAssistResponse> optimizeStatus({
    required String userId,
  }) =>
      _postOptimize('/v1/jarvis/optimize/status', userId: userId);

  Future<JarvisOrchestrateResponse> orchestrateAssist({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
    String? sessionId,
  }) =>
      _postOrchestrate(
        '/v1/jarvis/orchestrate/assist',
        userId: userId,
        text: text,
        context: context,
        sessionId: sessionId,
      );

  Future<JarvisOrchestrateResponse> orchestratePlan({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) =>
      _postOrchestrate(
        '/v1/jarvis/orchestrate/plan',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisOrchestrateResponse> orchestrateRun({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
    String? sessionId,
  }) =>
      _postOrchestrate(
        '/v1/jarvis/orchestrate/run',
        userId: userId,
        text: text,
        context: context,
        sessionId: sessionId,
      );

  Future<JarvisOrchestrateResponse> orchestrateStatus({
    required String userId,
  }) =>
      _postOrchestrate(
        '/v1/jarvis/orchestrate/status',
        userId: userId,
      );

  Future<bool> postMemoryEvent({
    required String userId,
    required String eventType,
    String? screen,
    String? action,
    String? topic,
    Map<String, dynamic>? payload,
  }) async {
    try {
      final body = <String, dynamic>{
        'eventType': eventType,
        if (screen != null) 'screen': screen,
        if (action != null) 'action': action,
        if (topic != null) 'topic': topic,
        'payload': payload ?? <String, dynamic>{},
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/memory/$userId/event'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisPredictionAssistResponse> predictionAssist({
    required String userId,
    String text = '',
    Map<String, dynamic> context = const {},
  }) =>
      _postPrediction(
        '/v1/jarvis/prediction/assist',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisPredictionAssistResponse> predictionFeedback({
    required String userId,
    required String suggestionId,
    required bool accepted,
    bool consentStore = false,
  }) =>
      _postPrediction(
        '/v1/jarvis/prediction/feedback',
        userId: userId,
        suggestionId: suggestionId,
        accepted: accepted,
        consentStore: consentStore,
      );

  Future<JarvisPredictionAssistResponse> predictionHabits({
    required String userId,
  }) =>
      _postPrediction(
        '/v1/jarvis/prediction/habits',
        userId: userId,
      );

  Future<JarvisPredictionAssistResponse> predictionPredict({
    required String userId,
    String? lastAction,
    String? screen,
    Map<String, dynamic> context = const {},
    bool force = false,
  }) =>
      _postPrediction(
        '/v1/jarvis/prediction/predict',
        userId: userId,
        lastAction: lastAction,
        screen: screen,
        context: context,
        force: force,
      );

  Future<JarvisPredictionAssistResponse> predictionPrefs({
    required String userId,
    bool? enabled,
    String? frequency,
    bool? quiet,
    bool consentStore = false,
  }) =>
      _postPrediction(
        '/v1/jarvis/prediction/prefs',
        userId: userId,
        enabled: enabled,
        frequency: frequency,
        quiet: quiet,
        consentStore: consentStore,
      );

  Future<JarvisPredictionAssistResponse> predictionPrepare({
    required String userId,
    String? suggestionId,
    String? actionHint,
    Map<String, dynamic> context = const {},
  }) =>
      _postPrediction(
        '/v1/jarvis/prediction/prepare',
        userId: userId,
        suggestionId: suggestionId,
        actionHint: actionHint,
        context: context,
      );

  Future<JarvisPredictiveAssistResponse> predictiveAssist({
    required String userId,
    String text = '',
    String? screen,
  }) =>
      _postPredictive(
        '/v1/jarvis/predictive/assist',
        userId: userId,
        text: text,
        screen: screen,
      );

  Future<JarvisPredictiveAssistResponse> predictiveFeedback({
    required String userId,
    String? suggestionId,
    bool? accepted,
    bool ignored = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        if (suggestionId != null) 'suggestionId': suggestionId,
        if (accepted != null) 'accepted': accepted,
        'ignored': ignored,
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/predictive/feedback'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisPredictiveAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisPredictiveAssistResponse(
        success: false,
        message: 'Predictive feedback failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisPredictiveAssistResponse(
        success: false,
        message: 'Impossible de joindre Predictive Intelligence.',
      );
    }
  }

  Future<JarvisPredictiveAssistResponse> predictivePredict({
    required String userId,
    String? screen,
    String text = '',
    Map<String, dynamic> context = const {},
    Map<String, dynamic> funetState = const {},
    bool force = false,
  }) =>
      _postPredictive(
        '/v1/jarvis/predictive/predict',
        userId: userId,
        screen: screen,
        text: text,
        context: context,
        funetState: funetState,
        force: force,
      );

  Future<JarvisPredictiveAssistResponse> predictiveStatus({
    required String userId,
  }) =>
      _postPredictive('/v1/jarvis/predictive/status', userId: userId);

  Future<JarvisProactiveAssistResponse> proactiveAssist({
    required String userId,
    String text = '',
    Map<String, dynamic> funetState = const {},
  }) =>
      _postProactive(
        '/v1/jarvis/proactive/assist',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisProactiveAssistResponse> proactiveDigest({
    required String userId,
    Map<String, dynamic> funetState = const {},
  }) =>
      _postProactive(
        '/v1/jarvis/proactive/digest',
        userId: userId,
        funetState: funetState,
      );

  Future<JarvisProactiveAssistResponse> proactiveEvaluate({
    required String userId,
    Map<String, dynamic> event = const {},
    List<dynamic> events = const [],
    Map<String, dynamic> funetState = const {},
    String scope = 'private',
  }) =>
      _postProactive(
        '/v1/jarvis/proactive/evaluate',
        userId: userId,
        event: event,
        events: events,
        funetState: funetState,
        scope: scope,
      );

  Future<JarvisProactiveAssistResponse> proactiveStatus({
    required String userId,
  }) =>
      _postProactive('/v1/jarvis/proactive/status', userId: userId);

  Future<JarvisRelationalAssistResponse> relationalAssist({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) =>
      _postRelational(
        '/v1/jarvis/relational/assist',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisRelationalAssistResponse> relationalQuery({
    required String userId,
    String text = '',
  }) =>
      _postRelational(
        '/v1/jarvis/relational/query',
        userId: userId,
        text: text,
      );

  Future<JarvisRelationalAssistResponse> relationalStatus({
    required String userId,
  }) =>
      _postRelational('/v1/jarvis/relational/status', userId: userId);

  Future<JarvisRelationalAssistResponse> relationalUnderstand({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) =>
      _postRelational(
        '/v1/jarvis/relational/understand',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisCommandResponse> reportActionResult({
    required String userId,
    required String actionId,
    required bool success,
    String? errorCode,
    String? detail,
    Map<String, dynamic>? payload,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'actionId': actionId,
        'success': success,
        if (errorCode != null) 'errorCode': errorCode,
        if (detail != null) 'detail': detail,
        'payload': payload ?? <String, dynamic>{},
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/actions/result'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCommandResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return const JarvisCommandResponse(
        success: false,
        action: JarvisActions.clarify,
        message:
            'L\'action a échoué. Vous pouvez reformuler ou réessayer.',
        payload: {},
      );
    } catch (_) {
      return const JarvisCommandResponse(
        success: false,
        action: JarvisActions.clarify,
        message:
            'L\'action a échoué. Vous pouvez reformuler ou réessayer.',
        payload: {},
      );
    }
  }

  Future<JarvisRepresentativeAssistResponse> representativeAssist({
    required String userId,
    String action = 'propose',
    String? permissionKey,
    String title = '',
    String description = '',
  }) =>
      _postRepresentative(
        '/v1/jarvis/representative/assist',
        userId: userId,
        action: action,
        permissionKey: permissionKey,
        title: title,
        description: description,
      );

  Future<JarvisRepresentativeAssistResponse> representativeDelegate({
    required String userId,
    String permissionKey = 'schedule_reminder',
    String title = '',
    String description = '',
  }) =>
      _postRepresentative(
        '/v1/jarvis/representative/delegate',
        userId: userId,
        action: 'delegate',
        permissionKey: permissionKey,
        title: title,
        description: description,
      );

  Future<JarvisRepresentativeAssistResponse> representativeExplain({
    required String userId,
    String permissionKey = 'draft_reply',
    String surface = 'me',
  }) =>
      _postRepresentative(
        '/v1/jarvis/representative/explain',
        userId: userId,
        action: 'explain',
        permissionKey: permissionKey,
        surface: surface,
      );

  Future<JarvisRepresentativeAssistResponse> representativeGrant({
    required String userId,
    required String permissionKey,
    String level = 'propose',
    bool granted = true,
    bool consentStore = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'permissionKey': permissionKey,
        'level': level,
        'granted': granted,
        'consentStore': consentStore,
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/representative/permissions/grant'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisRepresentativeAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisRepresentativeAssistResponse(
        success: false,
        message: 'Grant permission failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisRepresentativeAssistResponse(
        success: false,
        message: 'Impossible de joindre AI Representative.',
      );
    }
  }

  Future<JarvisRepresentativeAssistResponse> representativeInterrupt({
    required String userId,
    String? taskId,
  }) =>
      _postRepresentative(
        '/v1/jarvis/representative/interrupt',
        userId: userId,
        action: 'interrupt',
        taskId: taskId,
      );

  Future<JarvisRepresentativeAssistResponse> representativePermissions({
    required String userId,
  }) =>
      _postRepresentative(
        '/v1/jarvis/representative/permissions',
        userId: userId,
        action: 'permissions',
      );

  Future<JarvisRepresentativeAssistResponse> representativePropose({
    required String userId,
    String permissionKey = 'draft_reply',
    String title = '',
    String description = '',
    String surface = 'me',
  }) =>
      _postRepresentative(
        '/v1/jarvis/representative/propose',
        userId: userId,
        action: 'propose',
        permissionKey: permissionKey,
        title: title,
        description: description,
        surface: surface,
      );

  Future<JarvisRepresentativeAssistResponse> representativeRevoke({
    required String userId,
    required String permissionKey,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'permissionKey': permissionKey,
        'level': 'deny',
        'granted': false,
        'consentStore': true,
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/representative/permissions/revoke'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisRepresentativeAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisRepresentativeAssistResponse(
        success: false,
        message: 'Revoke permission failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisRepresentativeAssistResponse(
        success: false,
        message: 'Impossible de joindre AI Representative.',
      );
    }
  }

  Future<JarvisRepresentativeAssistResponse> representativeRun({
    required String userId,
    String permissionKey = 'open_home',
    String title = '',
    bool autoExecute = false,
    bool userConfirmed = false,
  }) =>
      _postRepresentative(
        '/v1/jarvis/representative/run',
        userId: userId,
        action: 'run',
        permissionKey: permissionKey,
        title: title,
        autoExecute: autoExecute,
        userConfirmed: userConfirmed,
      );

  Future<JarvisResearchAssistResponse> researchAssist({
    required String userId,
    String text = '',
  }) =>
      _postResearch(
        '/v1/jarvis/research-intel/assist',
        userId: userId,
        text: text,
        force: true,
      );

  Future<JarvisResearchAssistResponse> researchRun({
    required String userId,
    String text = '',
    bool offline = false,
    bool allowWeb = true,
  }) =>
      _postResearch(
        '/v1/jarvis/research-intel/run',
        userId: userId,
        text: text,
        offline: offline,
        allowWeb: allowWeb,
        force: true,
      );

  Future<JarvisResearchAssistResponse> researchStatus({
    required String userId,
  }) =>
      _postResearch('/v1/jarvis/research-intel/status', userId: userId);

  Future<JarvisResilienceAssistResponse> resilienceAssist({
    required String userId,
    String text = '',
  }) =>
      _postResilience(
        '/v1/jarvis/resilience/assist',
        userId: userId,
        text: text,
      );

  Future<JarvisResilienceAssistResponse> resilienceFailover({
    required String userId,
    required String component,
    bool allowExternal = false,
    bool consentExternal = false,
  }) =>
      _postResilience(
        '/v1/jarvis/resilience/failover',
        userId: userId,
        component: component,
        allowExternal: allowExternal,
        consentExternal: consentExternal,
      );

  Future<JarvisResilienceAssistResponse> resilienceNetwork({
    required String userId,
    required String event,
    String? operationId,
  }) =>
      _postResilience(
        '/v1/jarvis/resilience/network',
        userId: userId,
        event: event,
        operationId: operationId,
      );

  Future<JarvisResilienceAssistResponse> resilienceResync({
    required String userId,
    Map<String, dynamic> hostState = const {},
  }) =>
      _postResilience(
        '/v1/jarvis/resilience/resync',
        userId: userId,
        hostState: hostState,
      );

  Future<JarvisResilienceAssistResponse> resilienceStatus({
    required String userId,
  }) =>
      _postResilience('/v1/jarvis/resilience/status', userId: userId);

  Future<JarvisCommandResponse> resolveAction({
    required String userId,
    String text = '',
    String? actionId,
    Map<String, dynamic>? params,
    Map<String, dynamic>? context,
    String source = 'funet_voice',
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'text': text,
        'source': source,
        'context': context ?? <String, dynamic>{},
        'params': params ?? <String, dynamic>{},
        if (actionId != null && actionId.isNotEmpty) 'actionId': actionId,
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/actions/resolve'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisCommandResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisCommandResponse(
        success: false,
        action: JarvisActions.unknown,
        message: 'Jarvis est indisponible (${response.statusCode}).',
        payload: const {},
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisCommandResponse(
        success: false,
        action: JarvisActions.unknown,
        message:
            'Je rencontre un problème pour joindre Jarvis. Vérifiez que le serveur est démarré.',
        payload: {},
      );
    }
  }

  Future<JarvisScenarioSimulationAssistResponse> scenarioSimulationAssist({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) =>
      _postScenarioSimulation(
        '/v1/jarvis/scenario-simulation/assist',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisScenarioSimulationAssistResponse> scenarioSimulationDryRun({
    required String userId,
    String text = '',
  }) =>
      _postScenarioSimulation(
        '/v1/jarvis/scenario-simulation/dry-run',
        userId: userId,
        text: text,
      );

  Future<JarvisScenarioSimulationAssistResponse> scenarioSimulationStatus({
    required String userId,
  }) =>
      _postScenarioSimulation(
        '/v1/jarvis/scenario-simulation/status',
        userId: userId,
      );

  Future<JarvisScenarioSimulationAssistResponse> scenarioSimulationWhatIf({
    required String userId,
    String text = '',
  }) =>
      _postScenarioSimulation(
        '/v1/jarvis/scenario-simulation/what-if',
        userId: userId,
        text: text,
      );

  Future<Map<String, dynamic>?> searchMemory({
    required String userId,
    String query = '',
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/memory/search'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'userId': userId, 'query': query}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<JarvisSelfHealingAssistResponse> selfHealingAssist({
    required String userId,
    String text = '',
  }) =>
      _postSelfHealing(
        '/v1/jarvis/self-healing/assist',
        userId: userId,
        text: text,
      );

  Future<JarvisSelfHealingAssistResponse> selfHealingDetect({
    required String userId,
    String text = '',
  }) =>
      _postSelfHealing(
        '/v1/jarvis/self-healing/detect',
        userId: userId,
        text: text,
      );

  Future<JarvisSelfHealingAssistResponse> selfHealingRun({
    required String userId,
    String text = '',
  }) =>
      _postSelfHealing(
        '/v1/jarvis/self-healing/run',
        userId: userId,
        text: text,
      );

  Future<JarvisSelfHealingAssistResponse> selfHealingStatus({
    required String userId,
  }) =>
      _postSelfHealing('/v1/jarvis/self-healing/status', userId: userId);

  Future<JarvisSemanticAssistResponse> semanticAnalyze({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) =>
      _postSemantic(
        '/v1/jarvis/semantic/analyze',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisSemanticAssistResponse> semanticAssist({
    required String userId,
    String text = '',
    Map<String, dynamic> context = const {},
  }) =>
      _postSemantic(
        '/v1/jarvis/semantic/assist',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisSemanticAssistResponse> semanticAwareness({
    required String userId,
    Map<String, dynamic> context = const {},
  }) =>
      _postSemantic(
        '/v1/jarvis/semantic/awareness',
        userId: userId,
        context: context,
      );

  Future<JarvisSemanticAssistResponse> semanticConcepts({
    required String userId,
  }) =>
      _postSemantic('/v1/jarvis/semantic/concepts', userId: userId);

  Future<JarvisSemanticAssistResponse> semanticResolve({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) =>
      _postSemantic(
        '/v1/jarvis/semantic/resolve',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisSemanticAssistResponse> semanticSearch({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) =>
      _postSemantic(
        '/v1/jarvis/semantic/search',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisCommandResponse> sendVoiceUtterance({
    required String userId,
    required String text,
    required Map<String, dynamic> context,
    String source = 'funet_voice',
    String? locale,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return const JarvisCommandResponse(
        success: true,
        action: JarvisActions.clarify,
        message:
            'Je n\'ai pas compris votre demande. Pouvez-vous reformuler ?',
        payload: {'voice': {'speak': true, 'neverSilent': true}},
      );
    }

    try {
      final body = <String, dynamic>{
        'text': trimmed,
        'context': context,
        'source': source,
        if (locale != null && locale.isNotEmpty) 'locale': locale,
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/voice/session/$userId/utterance'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final payload =
            Map<String, dynamic>.from(json['payload'] as Map? ?? {});
        if (json['voice'] is Map) {
          payload.putIfAbsent(
            'voice',
            () => Map<String, dynamic>.from(json['voice'] as Map),
          );
        }
        if (json['sessionId'] != null) {
          payload.putIfAbsent('sessionId', () => json['sessionId']);
        }
        return JarvisCommandResponse(
          success: json['success'] == true,
          action: json['action'] as String? ?? JarvisActions.unknown,
          message: json['message'] as String? ?? '',
          payload: payload,
          requiresConfirmation: json['requiresConfirmation'] == true ||
              json['requires_confirmation'] == true,
        );
      }

      return JarvisCommandResponse(
        success: false,
        action: JarvisActions.unknown,
        message: response.statusCode >= 500
            ? 'Je rencontre un problème pour exécuter cette action.'
            : 'Jarvis est indisponible (${response.statusCode}).',
        payload: const {},
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisCommandResponse(
        success: false,
        action: JarvisActions.unknown,
        message:
            'Je rencontre un problème pour joindre Jarvis. Vérifiez que le serveur est démarré.',
        payload: {},
      );
    }
  }

  Future<JarvisSimulationAssistResponse> simulationAssist({
    required String userId,
    String text = '',
  }) =>
      _postSimulation(
        '/v1/jarvis/simulation/assist',
        userId: userId,
        text: text,
      );

  Future<JarvisSimulationAssistResponse> simulationCompare({
    required String userId,
    String text = '',
  }) =>
      _postSimulation(
        '/v1/jarvis/simulation/compare',
        userId: userId,
        text: text,
      );

  Future<JarvisSimulationAssistResponse> simulationRun({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) =>
      _postSimulation(
        '/v1/jarvis/simulation/run',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisSimulationAssistResponse> simulationStatus({
    required String userId,
  }) =>
      _postSimulation('/v1/jarvis/simulation/status', userId: userId);

  Future<JarvisSituationalAssistResponse> situationalAssist({
    required String userId,
    String text = '',
    Map<String, dynamic> funetState = const {},
  }) =>
      _postSituational(
        '/v1/jarvis/situational/assist',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisSituationalReasoningAssistResponse> situationalReasoningAssist({
    required String userId,
    String text = '',
  }) =>
      _postSituationalReasoning(
        '/v1/jarvis/situational-reasoning/assist',
        userId: userId,
        text: text,
      );

  Future<JarvisSituationalReasoningAssistResponse> situationalReasoningResolve({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) =>
      _postSituationalReasoning(
        '/v1/jarvis/situational-reasoning/resolve',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisSituationalReasoningAssistResponse> situationalReasoningStatus({
    required String userId,
  }) =>
      _postSituationalReasoning(
        '/v1/jarvis/situational-reasoning/status',
        userId: userId,
      );

  Future<JarvisSituationalReasoningAssistResponse> situationalReasoningSynthesize({
    required String userId,
    String text = '',
    Map<String, dynamic>? funetState,
  }) =>
      _postSituationalReasoning(
        '/v1/jarvis/situational-reasoning/synthesize',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisSituationalAssistResponse> situationalResolve({
    required String userId,
    String text = '',
    Map<String, dynamic> context = const {},
  }) =>
      _postSituational(
        '/v1/jarvis/situational/resolve',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisSituationalAssistResponse> situationalSnapshot({
    required String userId,
    String scope = 'private',
    String window = 'immediate',
    Map<String, dynamic> funetState = const {},
  }) =>
      _postSituational(
        '/v1/jarvis/situational/snapshot',
        userId: userId,
        scope: scope,
        window: window,
        funetState: funetState,
      );

  Future<JarvisSituationalAssistResponse> situationalStatus({
    required String userId,
  }) =>
      _postSituational('/v1/jarvis/situational/status', userId: userId);

  Future<JarvisSocialAssistResponse> socialAssist({
    required String userId,
    required String question,
    String surface = 'home',
    List<String> interests = const [],
    List<String> recentTopics = const [],
    List<Map<String, dynamic>> publicSignals = const [],
  }) =>
      _postSocial(
        '/v1/jarvis/social/assist',
        userId: userId,
        question: question,
        surface: surface,
        interests: interests,
        recentTopics: recentTopics,
        publicSignals: publicSignals,
      );

  Future<JarvisSocialAssistResponse> socialDiscover({
    required String userId,
    List<String> interests = const [],
    List<String> recentTopics = const [],
    List<Map<String, dynamic>> publicSignals = const [],
  }) =>
      _postSocial(
        '/v1/jarvis/social/discover',
        userId: userId,
        surface: 'discover',
        interests: interests,
        recentTopics: recentTopics,
        publicSignals: publicSignals,
      );

  Future<bool> socialFeedback({
    required String userId,
    required String kind,
    required bool accepted,
    String? topic,
    bool consentPersonalize = false,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/social/feedback'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'kind': kind,
              'accepted': accepted,
              if (topic != null) 'topic': topic,
              'consentPersonalize': consentPersonalize,
            }),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisSocialAssistResponse> socialNotificationsAssist({
    required String userId,
    List<Map<String, dynamic>> notificationHints = const [],
  }) =>
      _postSocial(
        '/v1/jarvis/social/notifications/assist',
        userId: userId,
        surface: 'notifications',
        notificationHints: notificationHints,
      );

  Future<JarvisSocialAssistResponse> socialRecommend({
    required String userId,
    String surface = 'home',
    List<String> interests = const [],
    List<String> recentTopics = const [],
    List<Map<String, dynamic>> publicSignals = const [],
  }) =>
      _postSocial(
        '/v1/jarvis/social/recommend',
        userId: userId,
        surface: surface,
        interests: interests,
        recentTopics: recentTopics,
        publicSignals: publicSignals,
      );

  Future<JarvisSocialAssistResponse> socialTrends({
    required String userId,
    List<String> recentTopics = const [],
    List<Map<String, dynamic>> publicSignals = const [],
  }) =>
      _postSocial(
        '/v1/jarvis/social/trends',
        userId: userId,
        surface: 'tendance',
        recentTopics: recentTopics,
        publicSignals: publicSignals,
      );

  Future<Map<String, dynamic>?> startVoiceSession({
    required String userId,
    String locale = 'fr_FR',
    bool alwaysOnPrepared = false,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/voice/session/start'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'locale': locale,
              'alwaysOnPrepared': alwaysOnPrepared,
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> stopVoiceSession({required String userId}) async {
    try {
      final response = await http
          .post(_uri('/v1/jarvis/voice/session/$userId/stop'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisStrategicPlanningAssistResponse> strategicPlanningAssist({
    required String userId,
    String text = '',
    List<dynamic>? options,
    bool force = false,
  }) =>
      _postStrategicPlanning(
        '/v1/jarvis/strategic-planning/assist',
        userId: userId,
        text: text,
        options: options,
        force: force,
      );

  Future<JarvisStrategicPlanningAssistResponse> strategicPlanningPlan({
    required String userId,
    String text = '',
    bool force = false,
    Map<String, dynamic>? funetState,
  }) =>
      _postStrategicPlanning(
        '/v1/jarvis/strategic-planning/plan',
        userId: userId,
        text: text,
        force: force,
        funetState: funetState,
      );

  Future<JarvisStrategicPlanningAssistResponse> strategicPlanningStatus({
    required String userId,
  }) =>
      _postStrategicPlanning(
        '/v1/jarvis/strategic-planning/status',
        userId: userId,
      );

  Future<JarvisStrategicPlanningAssistResponse> strategicPlanningUnderstand({
    required String userId,
    String text = '',
  }) =>
      _postStrategicPlanning(
        '/v1/jarvis/strategic-planning/understand',
        userId: userId,
        text: text,
      );

  Future<JarvisTrustSafetyAssistResponse> trustAccount({
    required String userId,
    List<Map<String, dynamic>> signals = const [],
  }) =>
      _postTrust(
        '/v1/jarvis/trust/account',
        userId: userId,
        eventType: 'login',
        surface: 'login',
        signals: signals,
      );

  Future<JarvisTrustSafetyAssistResponse> trustAnalyze({
    required String userId,
    String text = '',
    String eventType = 'content',
    String surface = 'post',
    String mediaType = 'text',
    List<String> mediaHints = const [],
    List<Map<String, dynamic>> signals = const [],
    bool consentAnalyze = true,
  }) =>
      _postTrust(
        '/v1/jarvis/trust/analyze',
        userId: userId,
        text: text,
        eventType: eventType,
        surface: surface,
        mediaType: mediaType,
        mediaHints: mediaHints,
        signals: signals,
        consentAnalyze: consentAnalyze,
      );

  Future<JarvisTrustSafetyAssistResponse> trustAssist({
    required String userId,
    String text = '',
    String eventType = 'content',
    String mediaType = 'text',
  }) =>
      _postTrust(
        '/v1/jarvis/trust/assist',
        userId: userId,
        text: text,
        eventType: eventType,
        mediaType: mediaType,
      );

  Future<JarvisTrustSafetyAssistResponse> trustContent({
    required String userId,
    String text = '',
    String mediaType = 'text',
    List<String> mediaHints = const [],
  }) =>
      _postTrust(
        '/v1/jarvis/trust/content',
        userId: userId,
        text: text,
        mediaType: mediaType,
        mediaHints: mediaHints,
        surface: 'post',
      );

  Future<JarvisUnderstandingAssistResponse> understandingAnalyze({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
    String source = 'funet_voice',
  }) =>
      _postUnderstanding(
        '/v1/jarvis/understanding/analyze',
        userId: userId,
        text: text,
        context: context,
        source: source,
      );

  Future<JarvisUnderstandingAssistResponse> understandingAssist({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
  }) =>
      _postUnderstanding(
        '/v1/jarvis/understanding/assist',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisUnderstandingFusionResponse> understandingFusionAssist({
    required String userId,
    String text = '',
  }) =>
      _postUnderstandingFusion(
        '/v1/jarvis/understanding-fusion/assist',
        userId: userId,
        text: text,
      );

  Future<JarvisUnderstandingFusionResponse> understandingFusionExplain({
    required String userId,
    String text = '',
  }) =>
      _postUnderstandingFusion(
        '/v1/jarvis/understanding-fusion/explain',
        userId: userId,
        text: text,
        explain: true,
      );

  Future<JarvisUnderstandingFusionResponse> understandingFusionStatus({
    required String userId,
  }) =>
      _postUnderstandingFusion(
        '/v1/jarvis/understanding-fusion/status',
        userId: userId,
      );

  Future<JarvisUnderstandingFusionResponse> understandingFusionUnderstand({
    required String userId,
    String text = '',
    Map<String, dynamic> context = const {},
    Map<String, dynamic> funetState = const {},
  }) =>
      _postUnderstandingFusion(
        '/v1/jarvis/understanding-fusion/understand',
        userId: userId,
        text: text,
        context: context,
        funetState: funetState,
      );

  Future<JarvisUnderstandingAssistResponse> understandingLearn({
    required String userId,
    required String alias,
    required String target,
    bool consentStore = false,
  }) async {
    try {
      final body = <String, dynamic>{
        'userId': userId,
        'alias': alias,
        'target': target,
        'consentStore': consentStore,
      };
      final response = await http
          .post(
            _uri('/v1/jarvis/understanding/learn'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return JarvisUnderstandingAssistResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }
      return JarvisUnderstandingAssistResponse(
        success: false,
        message: 'Learn alias failed (${response.statusCode}).',
      );
    } catch (error) {
      VoicePipelineLog.jarvisApiError(error);
      return const JarvisUnderstandingAssistResponse(
        success: false,
        message: 'Impossible de joindre Understanding.',
      );
    }
  }

  Future<JarvisUnderstandingAssistResponse> understandingResolve({
    required String userId,
    required String text,
    Map<String, dynamic> context = const {},
    String source = 'funet_voice',
  }) =>
      _postUnderstanding(
        '/v1/jarvis/understanding/resolve',
        userId: userId,
        text: text,
        context: context,
        source: source,
      );

  Future<JarvisUniversalResearchAssistResponse> universalResearch({
    required String userId,
    String text = '',
    bool offline = false,
    List<Map<String, dynamic>>? sources,
  }) =>
      _postUniversalResearch(
        '/v1/jarvis/universal-research/research',
        userId: userId,
        text: text,
        offline: offline,
        sources: sources,
      );

  Future<JarvisUniversalResearchAssistResponse> universalResearchAssist({
    required String userId,
    String text = '',
    bool offline = false,
  }) =>
      _postUniversalResearch(
        '/v1/jarvis/universal-research/assist',
        userId: userId,
        text: text,
        offline: offline,
      );

  Future<JarvisUniversalResearchAssistResponse> universalResearchCompare({
    required String userId,
    String text = '',
  }) =>
      _postUniversalResearch(
        '/v1/jarvis/universal-research/compare',
        userId: userId,
        text: text,
      );

  Future<JarvisUniversalResearchAssistResponse> universalResearchStatus({
    required String userId,
  }) =>
      _postUniversalResearch(
        '/v1/jarvis/universal-research/status',
        userId: userId,
      );

  Future<JarvisUserModelAssistResponse> userModelAdapt({
    required String userId,
    String text = '',
    Map<String, dynamic> funetState = const {},
  }) =>
      _postUserModel(
        '/v1/jarvis/user-model/adapt',
        userId: userId,
        text: text,
        funetState: funetState,
      );

  Future<JarvisUserModelAssistResponse> userModelAssist({
    required String userId,
    String text = '',
  }) =>
      _postUserModel(
        '/v1/jarvis/user-model/assist',
        userId: userId,
        text: text,
      );

  Future<JarvisUserModelAssistResponse> userModelSnapshot({
    required String userId,
    Map<String, dynamic> funetState = const {},
  }) =>
      _postUserModel(
        '/v1/jarvis/user-model/snapshot',
        userId: userId,
        funetState: funetState,
      );

  Future<JarvisUserModelAssistResponse> userModelStatus({
    required String userId,
  }) =>
      _postUserModel('/v1/jarvis/user-model/status', userId: userId);

  Future<JarvisVisionAssistResponse> visionAccessibility({
    required String userId,
    String mediaType = 'image',
    List<String> mediaHints = const [],
    String question = '',
    bool consentAnalyze = true,
  }) =>
      _postVision(
        '/v1/jarvis/vision/accessibility',
        userId: userId,
        mediaType: mediaType,
        mediaHints: mediaHints,
        question: question,
        consentAnalyze: consentAnalyze,
        accessibilityMode: true,
      );

  Future<JarvisVisionAssistResponse> visionAltText({
    required String userId,
    String mediaType = 'image',
    List<String> mediaHints = const [],
    bool consentAnalyze = true,
  }) =>
      _postVision(
        '/v1/jarvis/vision/alt-text',
        userId: userId,
        mediaType: mediaType,
        mediaHints: mediaHints,
        consentAnalyze: consentAnalyze,
        accessibilityMode: true,
      );

  Future<JarvisVisionAssistResponse> visionAnalyze({
    required String userId,
    String mediaType = 'image',
    List<String> mediaHints = const [],
    String question = '',
    bool consentAnalyze = true,
  }) =>
      _postVision(
        '/v1/jarvis/vision/analyze',
        userId: userId,
        mediaType: mediaType,
        mediaHints: mediaHints,
        question: question,
        consentAnalyze: consentAnalyze,
      );

  Future<JarvisVisionAssistResponse> visionAssist({
    required String userId,
    required String question,
    String mediaType = 'image',
    List<String> mediaHints = const [],
    bool consentAnalyze = true,
  }) =>
      _postVision(
        '/v1/jarvis/vision/assist',
        userId: userId,
        question: question,
        mediaType: mediaType,
        mediaHints: mediaHints,
        consentAnalyze: consentAnalyze,
      );

  Future<bool> visionFeedback({
    required String userId,
    required String kind,
    required bool accepted,
    String? suggestion,
    bool consentPersonalize = false,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/v1/jarvis/vision/feedback'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'userId': userId,
              'kind': kind,
              'accepted': accepted,
              if (suggestion != null) 'suggestion': suggestion,
              'consentPersonalize': consentPersonalize,
            }),
          )
          .timeout(const Duration(seconds: 5));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<JarvisVisionAssistResponse> visionOcr({
    required String userId,
    String mediaType = 'image',
    List<String> mediaHints = const [],
    bool consentAnalyze = true,
  }) =>
      _postVision(
        '/v1/jarvis/vision/ocr',
        userId: userId,
        mediaType: mediaType,
        mediaHints: mediaHints,
        consentAnalyze: consentAnalyze,
      );

  Future<JarvisWorldModelAssistResponse> worldModelAssist({
    required String userId,
    String text = '',
  }) =>
      _postWorldModel(
        '/v1/jarvis/world-model/assist',
        userId: userId,
        text: text,
      );

  Future<JarvisWorldModelAssistResponse> worldModelResolve({
    required String userId,
    String text = '',
    Map<String, dynamic> context = const {},
  }) =>
      _postWorldModel(
        '/v1/jarvis/world-model/resolve',
        userId: userId,
        text: text,
        context: context,
      );

  Future<JarvisWorldModelAssistResponse> worldModelSnapshot({
    required String userId,
    String scope = 'private',
    Map<String, dynamic> funetState = const {},
  }) =>
      _postWorldModel(
        '/v1/jarvis/world-model/snapshot',
        userId: userId,
        scope: scope,
        funetState: funetState,
      );

  Future<JarvisWorldModelAssistResponse> worldModelStatus({
    required String userId,
  }) =>
      _postWorldModel('/v1/jarvis/world-model/status', userId: userId);

}
