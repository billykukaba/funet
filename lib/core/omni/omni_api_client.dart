import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:funet/core/omni/omni_models.dart';
import 'package:funet/core/omni/omni_speech_clock.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';

/// HTTP client for Omni Core — commands, assistant, and chat.
class OmniApiClient {
  const OmniApiClient({this.baseUrl});

  final String? baseUrl;

  /// Conservé pour compatibilité CLI / tests.
  static String get defaultBaseUrl => FunetApiEndpoints.omniBaseUrl;

  String get _base => baseUrl ?? FunetApiEndpoints.omniBaseUrl;

  Uri _uri(String path) => Uri.parse('$_base$path');

  /// Sonde légère `/health` — ne crée aucun message de conversation.
  Future<bool> pingHealth() async {
    try {
      final response =
          await http.get(_uri('/health')).timeout(const Duration(seconds: 3));
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<OmniCommandResponse> sendCommand({
    required String userId,
    required String text,
    String source = 'funet_voice',
  }) async {
    VoicePipelineLog.omniApiSent(text);
    final response = await _postAssistant(
      path: '/omni/command',
      userId: userId,
      text: text,
      source: source,
    );
    VoicePipelineLog.omniApiResponse(response.action, response.message);
    return response;
  }

  Future<OmniCommandResponse> sendAssistant({
    required String userId,
    required String text,
    required Map<String, dynamic> context,
    String source = 'funet_voice',
  }) async {
    VoicePipelineLog.omniApiSent(text);
    final response = await _postAssistant(
      path: '/omni/assistant',
      userId: userId,
      text: text,
      source: source,
      context: context,
    );
    VoicePipelineLog.omniApiResponse(response.action, response.message);
    return response;
  }

  Future<OmniChatResponse> sendChat({
    required String userId,
    required String message,
    required Map<String, dynamic> context,
  }) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) {
      return const OmniChatResponse(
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
        return OmniChatResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }

      return OmniChatResponse(
        reply: 'Omni est momentanément indisponible.',
        isUnavailable: true,
      );
    } catch (_) {
      return const OmniChatResponse(
        reply: 'Omni est momentanément indisponible.',
        isUnavailable: true,
      );
    }
  }

  Future<OmniCommandResponse> _postAssistant({
    required String path,
    required String userId,
    required String text,
    required String source,
    Map<String, dynamic>? context,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return const OmniCommandResponse(
        success: false,
        action: OmniActions.unknown,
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
        return OmniCommandResponse.fromJson(
          jsonDecode(response.body) as Map<String, dynamic>,
        );
      }

      return OmniCommandResponse(
        success: false,
        action: OmniActions.unknown,
        message: 'Omni est indisponible (${response.statusCode}).',
        payload: const {},
      );
    } catch (error) {
      VoicePipelineLog.omniApiError(error);
      return const OmniCommandResponse(
        success: false,
        action: OmniActions.unknown,
        message:
            'Impossible de joindre Omni. Vérifiez que le serveur est démarré.',
        payload: {},
      );
    }
  }

  /// One turn of the local OMNI call. The server records only when [listen] is true.
  Future<OmniCallTurn> callTurn({
    required String userId,
    required String kind,
    bool listen = false,
    bool watch = false,
    String text = '',
    String source = 'funet_microphone',
    Uint8List? image,
    Uint8List? deviceAudio,
  }) async {
    try {
      final picture = image != null && image.isNotEmpty;
      final captured = deviceAudio != null && deviceAudio.isNotEmpty;
      final response = await http
          .post(
            _uri('/cognitive_super_core/call/turn'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'user_id': userId,
              'kind': kind,
              'mic_authorized': true,
              'camera_authorized': kind == 'video',
              'text': text,
              'source': text.trim().isEmpty && !captured && !picture ? 'text' : source,
              'listen': listen && text.trim().isEmpty && !captured,
              'watch': watch && !picture,
              if (picture) 'image_base64': base64Encode(image),
              if (captured) 'device_audio_base64': base64Encode(deviceAudio),
            }),
          )
          .timeout(Duration(seconds: picture || captured ? 90 : 45));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return OmniCallTurn(
          reachable: true,
          message: 'Appel indisponible (${response.statusCode}).',
        );
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final audio = body['audio_base64'];
      final reply = (body['reply'] ?? '').toString();
      final reason = (body['reason'] ?? body['transcript'] ?? '').toString();
      final durationMs = (body['duration_ms'] as num?)?.round() ?? 0;
      return OmniCallTurn(
        ok: body['status'] != 'blocked',
        reachable: true,
        message: reply.isNotEmpty ? reply : reason,
        visemes: [
          for (final mark in (body['visemes'] as List<dynamic>? ?? const []))
            mark.toString(),
        ],
        cues: [
          for (final row in (body['timeline'] as List<dynamic>? ?? const []))
            if (row is Map)
              OmniVisemeCue(
                tMs: (row['t_ms'] as num?)?.toDouble() ?? 0,
                viseme: (row['viseme'] ?? 'rest').toString(),
              ),
        ],
        duration: Duration(milliseconds: durationMs < 0 ? 0 : durationMs),
        wav: audio is String && audio.isNotEmpty ? base64Decode(audio) : null,
        fromWaveform: body['from_waveform'] == true,
      );
    } catch (error) {
      VoicePipelineLog.omniApiError(error);
      return const OmniCallTurn(
        reachable: false,
        message: 'Impossible de joindre Omni. Vérifiez que le serveur est démarré.',
      );
    }
  }

  /// Capability flags only. Does not open a peer and never claims two devices.
  Future<FunetCallMediaStatus> callMediaStatus() async {
    try {
      final response = await http
          .get(_uri('/cognitive_super_core/call/media_status'))
          .timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return const FunetCallMediaStatus();
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return FunetCallMediaStatus(
        installed: body['installed'] == true,
        webrtcMedia: body['webrtc_media'] == true,
        twoDevices: body['two_devices'] == true,
        turnConfigured: body['turn_configured'] == true,
        stun: (body['stun'] ?? 'stun:stun.l.google.com:19302').toString(),
        version: (body['version'] ?? '').toString(),
        license: (body['license'] ?? '').toString(),
      );
    } catch (error) {
      VoicePipelineLog.omniApiError(error);
      return const FunetCallMediaStatus();
    }
  }

  Future<bool> postCallSignal({
    required String userId,
    required String sessionId,
    required String role,
    required String payload,
  }) async {
    return _signalOk('/cognitive_super_core/call/signal', {
      'user_id': userId,
      'session_id': sessionId,
      'role': role,
      'payload': payload,
    }, stored: true);
  }

  Future<String> readCallSignal({
    required String userId,
    required String sessionId,
    required String role,
  }) async {
    try {
      final response = await http
          .post(
            _uri('/cognitive_super_core/call/signal/read'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'user_id': userId,
              'session_id': sessionId,
              'role': role,
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) return '';
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      return (body['payload'] ?? '').toString();
    } catch (error) {
      VoicePipelineLog.omniApiError(error);
      return '';
    }
  }

  Future<void> dropCallSignal({
    required String userId,
    required String sessionId,
  }) async {
    await _signalOk('/cognitive_super_core/call/signal/drop', {
      'user_id': userId,
      'session_id': sessionId,
    }, stored: false);
  }

  Future<bool> _signalOk(String path, Map<String, Object> body, {required bool stored}) async {
    try {
      final response = await http
          .post(
            _uri(path),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) return false;
      if (!stored) return true;
      final decoded = jsonDecode(response.body);
      return decoded is Map && decoded['stored'] == true;
    } catch (error) {
      VoicePipelineLog.omniApiError(error);
      return false;
    }
  }

  Future<void> endCall({required String userId}) async {
    try {
      await http
          .post(
            _uri('/cognitive_super_core/call/end'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'user_id': userId, 'kind': 'audio'}),
          )
          .timeout(const Duration(seconds: 8));
    } catch (error) {
      VoicePipelineLog.omniApiError(error);
    }
  }
}

class OmniCallTurn {
  const OmniCallTurn({
    this.ok = false,
    this.reachable = true,
    this.message = '',
    this.visemes = const [],
    this.cues = const [],
    this.duration = Duration.zero,
    this.wav,
    this.fromWaveform = false,
  });

  final bool ok;
  final bool reachable;
  final String message;
  final List<String> visemes;
  final List<OmniVisemeCue> cues;
  final Duration duration;
  final Uint8List? wav;
  final bool fromWaveform;
}

class FunetCallMediaStatus {
  const FunetCallMediaStatus({
    this.installed = false,
    this.webrtcMedia = false,
    this.twoDevices = false,
    this.turnConfigured = false,
    this.stun = 'stun:stun.l.google.com:19302',
    this.version = '',
    this.license = '',
  });

  final bool installed;
  final bool webrtcMedia;
  final bool twoDevices;
  final bool turnConfigured;
  final String stun;
  final String version;
  final String license;
}
