/// Azure AI Vision preparation — secrets via dart-define only.
///
/// ```
/// --dart-define=AZURE_VISION_KEY=...
/// --dart-define=AZURE_VISION_ENDPOINT=https://....cognitiveservices.azure.com/
/// --dart-define=AZURE_VISION_MOCK=true
/// ```
class AzureVisionConfig {
  const AzureVisionConfig({
    required this.key,
    required this.endpoint,
    this.mockMode = true,
  });

  final String key;
  final String endpoint;
  final bool mockMode;

  bool get isConfigured =>
      key.isNotEmpty && endpoint.isNotEmpty && !mockMode;

  factory AzureVisionConfig.fromEnvironment() {
    const key = String.fromEnvironment('AZURE_VISION_KEY', defaultValue: '');
    const endpoint =
        String.fromEnvironment('AZURE_VISION_ENDPOINT', defaultValue: '');
    const mockFlag =
        String.fromEnvironment('AZURE_VISION_MOCK', defaultValue: '');

    final forceMock = mockFlag.toLowerCase() == 'true' ||
        mockFlag == '1' ||
        key.isEmpty ||
        endpoint.isEmpty;

    return AzureVisionConfig(
      key: key,
      endpoint: endpoint,
      mockMode: forceMock,
    );
  }
}

/// Result of a connector call (never logs raw image bytes).
class VisionConnectorResult {
  const VisionConnectorResult({
    required this.description,
    required this.mock,
    this.error,
  });

  final String description;
  final bool mock;
  final String? error;
}

/// Prepares Azure AI Vision integration without embedding secrets.
class VisionConnector {
  VisionConnector({AzureVisionConfig? config})
      : _config = config ?? AzureVisionConfig.fromEnvironment();

  final AzureVisionConfig _config;

  AzureVisionConfig get config => _config;

  bool get isMock => _config.mockMode || !_config.isConfigured;

  /// Analyze authorized image bytes later; foundation returns mock description.
  Future<VisionConnectorResult> analyzeImage({
    List<int>? imageBytes,
    String? hint,
  }) async {
    if (isMock) {
      return VisionConnectorResult(
        mock: true,
        description: hint?.trim().isNotEmpty == true
            ? 'Azure Vision (mock) : $hint'
            : 'Azure Vision (mock) : analyse simulée — aucune image '
                'transmise aux logs, aucune clé utilisée.',
      );
    }

    // Live REST wiring comes later; refuse silent cloud calls without explicit enable.
    return const VisionConnectorResult(
      mock: false,
      description: 'Azure AI Vision configuré — appel live non activé dans cette phase.',
      error: 'live_not_enabled',
    );
  }
}
