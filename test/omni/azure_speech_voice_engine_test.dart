import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:funet/omni/omni.dart';

void main() {
  group('Azure Speech + Voice Engine + Omni Core', () {
    test(
      'Bonjour Omni: transcript → Core greeting → Azure TTS output',
      () async {
        final core = OmniCore();
        final player = RecordingVoiceAudioPlayer();
        final config = const AzureSpeechConfig(
          key: '',
          region: '',
          mockMode: true,
        );
        final client = AzureSpeechClient(config: config);
        final engine = VoiceEngine(
          omniCore: core,
          speechConfig: config,
          speechClient: client,
          audioPlayer: player,
        );

        engine.startListening();
        final turn = await engine.processTurn(
          forcedTranscript: 'Bonjour Omni',
        );

        expect(turn.transcript, 'Bonjour Omni');
        expect(
          turn.omniMessage,
          'Bonjour, je suis Omni. Comment puis-je vous aider ?',
        );
        expect(turn.ttsAudio, isNotEmpty);
        expect(turn.ttsMock, isTrue);
        expect(player.lastPlayed, isNotNull);
        expect(
          utf8.decode(player.lastPlayed!),
          contains('Bonjour, je suis Omni'),
        );

        engine.dispose();
      },
    );

    test('missing microphone/audio returns controlled STT error', () async {
      final engine = VoiceEngine(
        omniCore: OmniCore(),
        speechConfig: const AzureSpeechConfig(
          key: '',
          region: '',
          mockMode: true,
        ),
      );
      engine.startListening();
      final turn = await engine.processTurn();
      expect(turn.sttError, 'no_microphone_or_audio');
      expect(turn.omniMessage, isEmpty);
      engine.dispose();
    });

    test('stop listening cancels empty capture', () async {
      final engine = VoiceEngine(
        omniCore: OmniCore(),
        speechConfig: const AzureSpeechConfig(
          key: '',
          region: '',
          mockMode: true,
        ),
      );
      engine.stopListening();
      final turn = await engine.processTurn();
      expect(turn.sttError, 'listening_stopped');
      engine.dispose();
    });
  });
}
