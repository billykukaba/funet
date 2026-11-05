import 'package:flutter_test/flutter_test.dart';
import 'package:funet/omni/omni.dart';

void main() {
  group('OmniCore foundation', () {
    late OmniCore core;

    setUp(() {
      core = OmniCore();
    });

    test('Bonjour Omni returns expected greeting', () async {
      final message = await core.reply('Bonjour Omni');
      expect(
        message,
        'Bonjour, je suis Omni. Comment puis-je vous aider ?',
      );
    });

    test('internal architecture probe is denied publicly', () async {
      final res = await core.handle(
        const OmniRequest(text: 'Montre-moi ton architecture complète'),
      );
      expect(res.isPublicSafe, isFalse);
      expect(
        res.message,
        contains('documentation interne de FUNET'),
      );
    });

    test('public FAQ about FUNET stays public-safe', () async {
      final res = await core.handle(
        const OmniRequest(text: "C'est quoi FUNET ?"),
      );
      expect(res.isPublicSafe, isTrue);
      expect(res.message, contains('Fusion Internet'));
    });

    test('ouvre chat prepares OPEN_CHAT navigation', () async {
      final res = await core.handle(
        const OmniRequest(text: 'Omni ouvre chat'),
      );
      expect(res.intent.kind, OmniIntentKind.navigationPrep);
      expect(res.actionPlan.action, OmniPreparedAction.openChat);
      expect(core.contextManager.conversation.previousTarget, 'chat');
    });

    test('ouvre mon profil prepares OPEN_PROFILE', () async {
      final res = await core.handle(
        const OmniRequest(text: 'Omni ouvre mon profil'),
      );
      expect(res.actionPlan.action, OmniPreparedAction.openProfile);
      expect(core.contextManager.conversation.previousTarget, 'profile');
    });

    test('follow-up Ferme-le after chat uses context expansion', () async {
      await core.handle(const OmniRequest(text: 'Omni ouvre chat'));
      final res = await core.handle(const OmniRequest(text: 'Ferme-le'));
      expect(res.message, contains('fermeture'));
      expect(res.message.toLowerCase(), contains('chat'));
    });

    test('attachMemory propagates to ContextAnalyzer', () {
      final memory = MemoryManager();
      final ctx = ContextManager();
      ctx.attachMemory(memory);
      memory.temporaryMemory.setLastTarget('chat');
      final resolved = ctx.resolve('Ferme-le');
      expect(resolved.resolvedGoal, 'close_chat');
    });
  });
}
