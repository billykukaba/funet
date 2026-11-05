import 'package:flutter_test/flutter_test.dart';
import 'package:funet/features/fusion/domain/fusion_communication.dart';
import 'package:funet/features/fusion/domain/fusion_room.dart';
import 'package:funet/features/fusion/domain/fusion_session_controller.dart';

void main() {
  FusionSessionController host() => FusionSessionController(
        localDisplayName: 'Host',
        seedParticipantNames: const ['Host', 'Alex', 'Sam'],
      );

  group('Captions', () {
    test('off starting active pause error reconnect', () async {
      final s = host();
      expect(s.captionState, FusionCaptionServiceState.off);
      s.setCaptionsEnabled(true);
      expect(s.captionState, FusionCaptionServiceState.starting);
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(s.captionState, FusionCaptionServiceState.active);
      expect(s.captionsInView().isNotEmpty, isTrue);
      s.setCaptionServiceState(FusionCaptionServiceState.paused);
      expect(s.captionState, FusionCaptionServiceState.paused);
      s.setCaptionServiceState(FusionCaptionServiceState.error);
      expect(s.captionState, FusionCaptionServiceState.error);
      s.setCaptionServiceState(FusionCaptionServiceState.reconnecting);
      expect(s.captionState, FusionCaptionServiceState.reconnecting);
      s.setCaptionsEnabled(false);
      expect(s.captionState, FusionCaptionServiceState.off);
      s.dispose();
    });
  });

  group('Translation', () {
    test('language preference and display modes', () async {
      final s = host();
      s.setCaptionsEnabled(true);
      await Future<void>.delayed(const Duration(milliseconds: 700));
      s.setTranslationEnabled(true);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(s.translationState, FusionTranslationServiceState.translating);
      s.setPreferredLanguage('en-US');
      expect(s.preferredLanguageCode, 'en-US');
      s.setCaptionDisplayMode(FusionCaptionDisplayMode.both);
      expect(s.captionDisplayMode, FusionCaptionDisplayMode.both);
      final line = s.latestCaption;
      expect(line?.translatedText, isNotNull);
      s.setCaptionDisplayMode(FusionCaptionDisplayMode.original);
      s.setCaptionDisplayMode(FusionCaptionDisplayMode.translated);
      s.dispose();
    });
  });

  group('Context + OMNI', () {
    test('events and omni presence', () {
      final s = host();
      expect(s.omniPresence, FusionOmniPresenceState.available);
      s.setOmniEnabledForSession(false);
      expect(s.omniPresence, FusionOmniPresenceState.inactive);
      s.setOmniEnabledForSession(true);
      s.setOmniPresence(FusionOmniPresenceState.analyzing);
      expect(s.omniPresence, FusionOmniPresenceState.analyzing);
      s.pushContextEvent(
        FusionContextEvent(
          id: 'e1',
          roomId: FusionRoom.mainId,
          type: FusionContextEventType.question,
          title: 'OMNI a détecté une question',
          at: DateTime.now(),
        ),
      );
      expect(s.latestContextCard?.type, FusionContextEventType.question);
      s.dismissContextEvent('e1');
      expect(s.latestContextCard, isNull);
      s.dispose();
    });
  });

  group('Rooms', () {
    test('captions are isolated per room', () async {
      final s = host();
      s.setCaptionsEnabled(true);
      await Future<void>.delayed(const Duration(milliseconds: 700));
      final mainCount = s.captionsInView().length;
      expect(mainCount, greaterThan(0));
      final room = s.createBreakoutRoom(name: 'Design')!;
      s.joinRoom(room.id);
      expect(s.captionsInView(), isEmpty);
      s.setCaptionServiceState(FusionCaptionServiceState.active);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      // Force one caption in breakout by toggling active path.
      s.setCaptionsEnabled(false);
      s.setCaptionsEnabled(true);
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(s.captionsInView().isNotEmpty, isTrue);
      final breakoutCount = s.captionsInView().length;
      s.leaveBreakoutToMain();
      expect(s.captionsInView().length, mainCount);
      expect(breakoutCount, greaterThan(0));
      // Language preference is personal (session), not room-bound.
      s.setPreferredLanguage('es');
      s.joinRoom(room.id);
      expect(s.preferredLanguageCode, 'es');
      s.dispose();
    });
  });
}
