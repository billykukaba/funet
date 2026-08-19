import 'package:funet/core/network/funet_api_endpoints.dart';

/// Jarvis backend configuration for FUNET voice commands.
///
/// Source de vérité URL : [FunetApiEndpoints.jarvisBaseUrl] (port **8001**).
abstract final class JarvisConfig {
  static String get baseUrl => FunetApiEndpoints.jarvisBaseUrl;

  static const String commandPath = '/jarvis/command';
  static const String voiceSource = 'funet_voice';
}
