/// Azure Speech configuration — secrets via dart-define / environment only.
///
/// Example:
/// ```
/// flutter run --dart-define=AZURE_SPEECH_KEY=... --dart-define=AZURE_SPEECH_REGION=westeurope
/// ```
class AzureSpeechConfig {
  const AzureSpeechConfig({
    required this.key,
    required this.region,
    this.language = 'fr-FR',
    this.voiceName = 'fr-FR-DeniseNeural',
    this.mockMode = false,
    this.requestTimeout = const Duration(seconds: 20),
  });

  final String key;
  final String region;
  final String language;
  final String voiceName;
  final bool mockMode;
  final Duration requestTimeout;

  bool get isConfigured =>
      key.isNotEmpty && region.isNotEmpty && !mockMode;

  /// Loads from compile-time environment (never hardcode secrets in source).
  factory AzureSpeechConfig.fromEnvironment() {
    const key = String.fromEnvironment('AZURE_SPEECH_KEY', defaultValue: '');
    const region =
        String.fromEnvironment('AZURE_SPEECH_REGION', defaultValue: '');
    const language =
        String.fromEnvironment('AZURE_SPEECH_LANGUAGE', defaultValue: 'fr-FR');
    const voice = String.fromEnvironment(
      'AZURE_SPEECH_VOICE',
      defaultValue: 'fr-FR-DeniseNeural',
    );
    const mockFlag =
        String.fromEnvironment('AZURE_SPEECH_MOCK', defaultValue: '');

    final forceMock = mockFlag.toLowerCase() == 'true' ||
        mockFlag == '1' ||
        (key.isEmpty || region.isEmpty);

    return AzureSpeechConfig(
      key: key,
      region: region,
      language: language,
      voiceName: voice,
      mockMode: forceMock,
    );
  }

  Uri sttEndpoint() {
    return Uri.parse(
      'https://$region.stt.speech.microsoft.com/speech/recognition/conversation/'
      'cognitiveservices/v1?language=$language&format=simple',
    );
  }

  Uri ttsEndpoint() {
    return Uri.parse(
      'https://$region.tts.speech.microsoft.com/cognitiveservices/v1',
    );
  }
}
