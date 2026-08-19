import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/integration/funet_jarvis_compat.dart';
import 'package:jarvis_sdk/voice/voice.dart';

void main() {
  group('Voice Runtime Manager', () {
    late RecordingFunetNavigationBridge bridge;
    late VoiceRuntimeManager runtime;

    setUp(() {
      bridge = RecordingFunetNavigationBridge();
      runtime = VoiceRuntimeManager(navigationBridge: bridge);
    });

    tearDown(() {
      runtime.dispose();
    });

    test('startSession initializes all voice components', () async {
      final start = await runtime.startSession(sessionId: 'voice_1');

      expect(start.success, isTrue);
      expect(start.sessionId, 'voice_1');
      expect(runtime.isRunning, isTrue);
      expect(runtime.state.phase, VoiceRuntimePhase.listening);
      expect(runtime.microphone.isOpen, isTrue);
      expect(runtime.microphone.hasPermission, isTrue);
      expect(runtime.audioSession.isActive, isTrue);
      expect(runtime.voiceEngine.isListening, isTrue);
      expect(runtime.conversation.sessions.isActive, isTrue);
      expect(runtime.wakeWord.isArmed, isTrue);
    });

    test('microphone loss → user message + clean recovery', () async {
      await runtime.startSession();
      expect(runtime.microphone.isOpen, isTrue);

      final recovery = await runtime.handleMicrophoneLoss();

      expect(recovery.userMessage, isNotEmpty);
      expect(recovery.recovered, isTrue);
      expect(runtime.microphone.isOpen, isTrue);
      expect(runtime.state.phase, VoiceRuntimePhase.listening);
      expect(runtime.voiceEngine.isListening, isTrue);
      expect(runtime.microphone.recoverAttempts, 1);
    });

    test('endSession closes conversation and releases resources', () async {
      await runtime.startSession(sessionId: 'voice_end');
      await runtime.handleUtterance('Jarvis ouvre Flow.', speak: false);

      await runtime.endSession();

      expect(runtime.activeSessionId, isNull);
      expect(runtime.isRunning, isFalse);
      expect(runtime.state.phase, VoiceRuntimePhase.stopped);
      expect(runtime.microphone.isOpen, isFalse);
      expect(runtime.audioSession.status, AudioSessionStatus.inactive);
      expect(runtime.voiceEngine.isListening, isFalse);
      expect(runtime.conversation.sessions.isActive, isFalse);
      expect(runtime.wakeWord.isArmed, isFalse);
      expect(runtime.microphone.closeCount, greaterThanOrEqualTo(1));
      expect(runtime.audioSession.deactivateCount, greaterThanOrEqualTo(1));
    });
  });
}
