import 'package:funet/jarvis/integrations/azure/azure_speech_config.dart';

/// Builds authenticated headers for Azure Speech REST calls.
class AzureAuthManager {
  const AzureAuthManager(this.config);

  final AzureSpeechConfig config;

  /// Subscription key header (key never logged).
  Map<String, String> speechHeaders({
    required String contentType,
    String? accept,
  }) {
    if (!config.isConfigured) {
      throw StateError(
        'Azure Speech is not configured. Provide AZURE_SPEECH_KEY and '
        'AZURE_SPEECH_REGION via --dart-define (or enable mock mode).',
      );
    }
    return {
      'Ocp-Apim-Subscription-Key': config.key,
      'Content-Type': contentType,
      if (accept != null) 'Accept': accept,
      'User-Agent': 'FUNET-Jarvis/1.0',
    };
  }

  Map<String, String> sttHeaders() => speechHeaders(
        contentType: 'audio/wav; codecs=audio/pcm; samplerate=16000',
        accept: 'application/json',
      );

  Map<String, String> ttsHeaders() => speechHeaders(
        contentType: 'application/ssml+xml',
        accept: 'audio/mpeg',
      );

  bool get hasCredentials => config.isConfigured;
}
