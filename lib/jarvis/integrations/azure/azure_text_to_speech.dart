import 'package:funet/jarvis/integrations/azure/azure_speech_client.dart';

/// Azure Text-To-Speech adapter for Voice Engine.
class AzureTextToSpeech {
  AzureTextToSpeech(this.client);

  final AzureSpeechClient client;

  /// Synthesizes [text] to audio bytes (mp3 when live; mock marker when mock).
  Future<AzureTtsResult> synthesize(String text) {
    return client.textToSpeech(text);
  }
}
