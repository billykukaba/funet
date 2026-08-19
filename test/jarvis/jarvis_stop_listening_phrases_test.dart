import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/voice/jarvis_conversation_handler.dart';

void main() {
  group('JarvisConversationHandler.tryStopListening', () {
    test('recognizes natural deactivate phrases', () {
      const phrases = [
        'Jarvis, désactive-toi',
        'Jarvis, désactive ton écoute',
        'Jarvis, arrête ton écoute',
        'Jarvis, coupe l\'écoute',
        'Jarvis, arrête d\'écouter',
        'Jarvis, désactive le mode écoute',
        'stop listening',
      ];
      for (final phrase in phrases) {
        final reply = JarvisConversationHandler.tryStopListening(phrase);
        expect(reply, isNotNull, reason: phrase);
        expect(reply!.stopListening, isTrue, reason: phrase);
      }
    });

    test('does not stop on generic jarvis wake', () {
      expect(
        JarvisConversationHandler.tryStopListening('Jarvis'),
        isNull,
      );
      expect(
        JarvisConversationHandler.tryStopListening('hey jarvis'),
        isNull,
      );
    });
  });
}
