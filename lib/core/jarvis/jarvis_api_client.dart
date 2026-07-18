import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// HTTP client for Jarvis Core — commands, assistant, and chat.
class JarvisApiClient {
  const JarvisApiClient({this.baseUrl});

  final String? baseUrl;

  static const defaultBaseUrl = String.fromEnvironment(
    'JARVIS_API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  String get _base => baseUrl ?? defaultBaseUrl;

  Uri _uri(String path) => Uri.parse('$_base$path');

  Future<JarvisCommandResponse> sendCommand({
    required String userId,
    required String text,
    String source = 'funet_voice',
  }) async {
    VoicePipelineLog.jarvisApiSent(text);
    final response = await _postAssistant(
      path: '/jarvis/command',
      userId: userId,
      text: text,
      source: source,
    );
    VoicePipelineLog.jarvisApiResponse(response.action, response.message);
    return response;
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

  Future<JarvisChatResponse> sendChat({
    required String userId,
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

  Future<JarvisCommandResponse> _postAssistant({
    required String path,
    required String userId,
    required String text,
    required String source,
    Map<String, dynamic>? context,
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
}
