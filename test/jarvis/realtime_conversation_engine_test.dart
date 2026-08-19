import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/integration/funet_jarvis_compat.dart';
import 'package:jarvis_sdk/conversation/conversation.dart';

void main() {
  group('Jarvis Realtime Conversation Engine', () {
    late RecordingFunetNavigationBridge bridge;
    late RecordingInterruptiblePlayback playback;
    late JarvisRealtimeConversationEngine engine;

    setUp(() {
      bridge = RecordingFunetNavigationBridge();
      playback = RecordingInterruptiblePlayback();
      engine = JarvisRealtimeConversationEngine(
        navigationBridge: bridge,
        interruptionManager: InterruptionManager(playback: playback),
      );
      engine.startSession(sessionId: 'test_session');
    });

    tearDown(() {
      engine.endSession();
    });

    test('ouvre Flow puis correction → Chat', () async {
      final first = await engine.handleUtterance('Jarvis ouvre Flow.');
      expect(first.dialogue.isCorrection, isFalse);
      expect(bridge.opened, contains('flow'));

      final second =
          await engine.handleUtterance('Non, ouvre plutôt Chat.');
      expect(second.dialogue.isCorrection, isTrue);
      expect(second.intelligence?.intention.isCorrection, isTrue);
      expect(bridge.opened, contains('chat'));
      expect(second.assistantMessage.toLowerCase(), contains('adapte'));
    });

    test('trouve mon ami puis envoie-lui un message → contexte conservé',
        () async {
      final find = await engine.handleUtterance('Trouve mon ami.');
      expect(find.dialogue.resolvedAction, 'find_friend');
      expect(engine.state.lastEntity, 'ami');
      expect(engine.state.lastEntityKind, 'friend');

      final send = await engine.handleUtterance('Envoie-lui un message.');
      expect(send.dialogue.isFollowUp, isTrue);
      expect(send.dialogue.resolvedEntity, 'ami');
      expect(send.dialogue.resolvedAction, 'send_message');
      expect(send.assistantMessage, contains('ami'));
      expect(engine.state.lastEntity, 'ami');
    });

    test('Stop pendant la parole → TTS arrêté', () async {
      await engine.handleUtterance('Jarvis ouvre Flow.');
      expect(playback.isSpeaking, isTrue);

      final stop = await engine.handleUtterance('Stop.');
      expect(stop.interrupted, isTrue);
      expect(stop.dialogue.isStop, isTrue);
      expect(playback.isSpeaking, isFalse);
      expect(playback.stopCount, greaterThanOrEqualTo(1));
      expect(stop.assistantMessage.toLowerCase(), contains('arrête'));
    });

    test('endSession clears temporary state (no permanent store)', () {
      engine.state.topic = 'secret_topic';
      engine.state.lastEntity = 'ami';
      engine.endSession();
      expect(engine.sessions.isActive, isFalse);
      expect(engine.state.topic, isNull);
      expect(engine.state.lastEntity, isNull);
    });
  });
}
