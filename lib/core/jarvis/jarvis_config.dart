/// Jarvis backend configuration for FUNET voice commands.
abstract final class JarvisConfig {
  static const String baseUrl = String.fromEnvironment(
    'JARVIS_API_URL',
    defaultValue: 'http://localhost:3847',
  );

  static const String commandPath = '/jarvis/command';
  static const String voiceSource = 'funet_voice';
}
