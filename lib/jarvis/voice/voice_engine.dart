import 'dart:typed_data';

import 'package:funet/jarvis/core/jarvis_core.dart';
import 'package:funet/jarvis/integrations/azure/azure_speech_client.dart';
import 'package:funet/jarvis/integrations/azure/azure_speech_config.dart';
import 'package:funet/jarvis/integrations/azure/azure_speech_to_text.dart';
import 'package:funet/jarvis/integrations/azure/azure_text_to_speech.dart';
import 'package:funet/jarvis/models/jarvis_models.dart';

/// Independent voice layer:
/// Mic/Audio → Azure STT → Jarvis Core → Azure TTS → audio out.
///
/// Does **not** modify Jarvis Core internals.
class VoiceEngine {
  VoiceEngine({
    required JarvisCore jarvisCore,
    AzureSpeechConfig? speechConfig,
    AzureSpeechClient? speechClient,
    AzureSpeechToText? speechToText,
    AzureTextToSpeech? textToSpeech,
    VoiceAudioPlayer? audioPlayer,
  })  : _jarvisCore = jarvisCore,
        _config = speechConfig ?? AzureSpeechConfig.fromEnvironment(),
        _player = audioPlayer ?? SilentVoiceAudioPlayer() {
    _client = speechClient ??
        AzureSpeechClient(config: _config);
    _stt = speechToText ?? AzureSpeechToText(_client);
    _tts = textToSpeech ?? AzureTextToSpeech(_client);
  }

  final JarvisCore _jarvisCore;
  final AzureSpeechConfig _config;
  late final AzureSpeechClient _client;
  late final AzureSpeechToText _stt;
  late final AzureTextToSpeech _tts;
  final VoiceAudioPlayer _player;

  bool _listening = false;
  bool get isListening => _listening;
  bool get isMockSpeech => _config.mockMode;

  /// Starts a listen session marker (stop via [stopListening]).
  void startListening() => _listening = true;

  void stopListening() => _listening = false;

  /// Full turn: audio/text → Core → TTS playback.
  Future<VoiceTurnResult> processTurn({
    Uint8List? audioBytes,
    String? forcedTranscript,
  }) async {
    final cancelled = !_listening &&
        forcedTranscript == null &&
        (audioBytes == null || audioBytes.isEmpty);

    final stt = await _stt.transcribe(
      audioBytes,
      forcedTranscript: forcedTranscript,
      listeningCancelled: cancelled && forcedTranscript == null,
    );

    if (stt.error == 'listening_stopped') {
      return VoiceTurnResult(
        transcript: '',
        jarvisMessage: '',
        ttsAudio: const <int>[],
        sttError: stt.error,
        ttsError: null,
        jarvisResponse: null,
      );
    }

    if (stt.error == 'no_microphone_or_audio' &&
        (forcedTranscript == null || forcedTranscript.isEmpty)) {
      return VoiceTurnResult(
        transcript: '',
        jarvisMessage: '',
        ttsAudio: const <int>[],
        sttError: stt.error,
        ttsError: null,
        jarvisResponse: null,
      );
    }

    final transcript = stt.text.trim();
    if (transcript.isEmpty) {
      return VoiceTurnResult(
        transcript: '',
        jarvisMessage: '',
        ttsAudio: const <int>[],
        sttError: stt.error ?? 'empty_transcript',
        ttsError: null,
        jarvisResponse: null,
      );
    }

    final coreResponse = await _jarvisCore.handle(
      JarvisRequest(text: transcript),
    );

    final tts = await _tts.synthesize(coreResponse.message);
    if (tts.isSuccess) {
      await _player.play(tts.audioBytes);
    }

    return VoiceTurnResult(
      transcript: transcript,
      jarvisMessage: coreResponse.message,
      ttsAudio: tts.audioBytes,
      sttError: stt.error,
      ttsError: tts.error,
      jarvisResponse: coreResponse,
      ttsMock: tts.mock,
    );
  }

  void dispose() {
    stopListening();
    _client.close();
  }
}

class VoiceTurnResult {
  const VoiceTurnResult({
    required this.transcript,
    required this.jarvisMessage,
    required this.ttsAudio,
    required this.sttError,
    required this.ttsError,
    required this.jarvisResponse,
    this.ttsMock = false,
  });

  final String transcript;
  final String jarvisMessage;
  final List<int> ttsAudio;
  final String? sttError;
  final String? ttsError;
  final JarvisCoreResponse? jarvisResponse;
  final bool ttsMock;
}

/// Pluggable playback (real player later; silent/mock for tests).
abstract class VoiceAudioPlayer {
  Future<void> play(List<int> audioBytes);
}

class SilentVoiceAudioPlayer implements VoiceAudioPlayer {
  @override
  Future<void> play(List<int> audioBytes) async {}
}

/// Records last played payload for tests.
class RecordingVoiceAudioPlayer implements VoiceAudioPlayer {
  List<int>? lastPlayed;

  @override
  Future<void> play(List<int> audioBytes) async {
    lastPlayed = List<int>.from(audioBytes);
  }
}
