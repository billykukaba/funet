/// Omni backend configuration for FUNET voice commands.
abstract final class OmniConfig {
  static const String baseUrl = String.fromEnvironment(
    'OMNI_API_URL',
    defaultValue: 'http://localhost:3847',
  );

  static const String commandPath = '/omni/command';
  static const String voiceSource = 'funet_voice';
}
