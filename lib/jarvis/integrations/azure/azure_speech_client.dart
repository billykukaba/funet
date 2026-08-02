import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:funet/jarvis/integrations/azure/azure_auth_manager.dart';
import 'package:funet/jarvis/integrations/azure/azure_speech_config.dart';

/// Low-level Azure Speech REST client (STT + TTS).
class AzureSpeechClient {
  AzureSpeechClient({
    required AzureSpeechConfig config,
    http.Client? httpClient,
  })  : config = config,
        auth = AzureAuthManager(config),
        _http = httpClient ?? http.Client();

  final AzureSpeechConfig config;
  final AzureAuthManager auth;
  final http.Client _http;

  bool get isMock => config.mockMode;

  /// Speech-to-Text: WAV/PCM audio bytes → transcript.
  Future<AzureSttResult> speechToText(Uint8List audioBytes) async {
    if (config.mockMode) {
      return const AzureSttResult(
        text: '',
        mock: true,
        recognitionStatus: 'MockNotImplemented',
      );
    }

    if (audioBytes.isEmpty) {
      return const AzureSttResult(
        text: '',
        mock: false,
        recognitionStatus: 'EmptyAudio',
        error: 'empty_audio',
      );
    }

    try {
      final response = await _http
          .post(
            config.sttEndpoint(),
            headers: auth.sttHeaders(),
            body: audioBytes,
          )
          .timeout(config.requestTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return AzureSttResult(
          text: '',
          mock: false,
          recognitionStatus: 'HttpError',
          error: 'stt_http_${response.statusCode}',
        );
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final status = json['RecognitionStatus']?.toString() ?? 'Unknown';
      final display = json['DisplayText']?.toString() ?? '';
      return AzureSttResult(
        text: display.trim(),
        mock: false,
        recognitionStatus: status,
      );
    } on Exception catch (e) {
      return AzureSttResult(
        text: '',
        mock: false,
        recognitionStatus: 'NetworkError',
        error: e.toString(),
      );
    }
  }

  /// Text-to-Speech: text → audio bytes (mp3).
  Future<AzureTtsResult> textToSpeech(String text) async {
    final prepared = text.trim();
    if (prepared.isEmpty) {
      return const AzureTtsResult(
        audioBytes: <int>[],
        mock: false,
        error: 'empty_text',
      );
    }

    if (config.mockMode) {
      // Deterministic mock payload for tests (not real audio).
      final mock = utf8.encode('AZURE_TTS_MOCK:$prepared');
      return AzureTtsResult(audioBytes: mock, mock: true);
    }

    final ssml = '''
<speak version='1.0' xml:lang='${config.language}'>
  <voice xml:lang='${config.language}' name='${config.voiceName}'>
    ${_xmlEscape(prepared)}
  </voice>
</speak>''';

    try {
      final response = await _http
          .post(
            config.ttsEndpoint(),
            headers: {
              ...auth.ttsHeaders(),
              'X-Microsoft-OutputFormat': 'audio-16khz-128kbitrate-mono-mp3',
            },
            body: ssml,
          )
          .timeout(config.requestTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return AzureTtsResult(
          audioBytes: const <int>[],
          mock: false,
          error: 'tts_http_${response.statusCode}',
        );
      }

      return AzureTtsResult(
        audioBytes: response.bodyBytes,
        mock: false,
      );
    } on Exception catch (e) {
      return AzureTtsResult(
        audioBytes: const <int>[],
        mock: false,
        error: e.toString(),
      );
    }
  }

  void close() => _http.close();

  static String _xmlEscape(String value) {
    return value
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }
}

class AzureSttResult {
  const AzureSttResult({
    required this.text,
    required this.mock,
    required this.recognitionStatus,
    this.error,
  });

  final String text;
  final bool mock;
  final String recognitionStatus;
  final String? error;

  bool get isSuccess =>
      error == null && text.isNotEmpty && recognitionStatus == 'Success';
}

class AzureTtsResult {
  const AzureTtsResult({
    required this.audioBytes,
    required this.mock,
    this.error,
  });

  final List<int> audioBytes;
  final bool mock;
  final String? error;

  bool get isSuccess => error == null && audioBytes.isNotEmpty;
}
