import 'dart:typed_data';

import 'package:funet/jarvis/integrations/azure/azure_speech_client.dart';

/// Azure Speech-To-Text adapter for Voice Engine.
class AzureSpeechToText {
  AzureSpeechToText(this.client);

  final AzureSpeechClient client;

  /// Converts microphone/audio bytes to text.
  ///
  /// [forcedTranscript] bypasses network (tests / offline dictation injection).
  Future<AzureSttResult> transcribe(
    Uint8List? audioBytes, {
    String? forcedTranscript,
    bool listeningCancelled = false,
  }) async {
    if (listeningCancelled) {
      return const AzureSttResult(
        text: '',
        mock: false,
        recognitionStatus: 'Cancelled',
        error: 'listening_stopped',
      );
    }

    if (forcedTranscript != null && forcedTranscript.trim().isNotEmpty) {
      return AzureSttResult(
        text: forcedTranscript.trim(),
        mock: client.isMock,
        recognitionStatus: 'Success',
      );
    }

    if (audioBytes == null || audioBytes.isEmpty) {
      return const AzureSttResult(
        text: '',
        mock: false,
        recognitionStatus: 'NoMicrophoneOrAudio',
        error: 'no_microphone_or_audio',
      );
    }

    return client.speechToText(audioBytes);
  }
}
