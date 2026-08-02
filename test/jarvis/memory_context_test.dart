import 'package:flutter_test/flutter_test.dart';
import 'package:funet/jarvis/jarvis.dart';

void main() {
  group('Memory Manager + Context Manager', () {
    late MemoryManager memory;
    late ContextManager context;

    setUp(() {
      memory = MemoryManager();
      context = ContextManager(memoryManager: memory);
    });

    test('temporary memory: Ferme-le refers to Chat', () {
      context.observe('Je veux ouvrir Chat.');
      expect(memory.temporaryMemory.lastTarget, 'chat');
      expect(context.conversation.previousTarget, 'chat');

      final resolved = context.resolve('Ferme-le.');
      expect(resolved.referent, 'chat');
      expect(resolved.resolvedGoal, 'close_chat');
      expect(resolved.expandedText, 'ferme chat');
    });

    test('user memory asks authorization before permanent store', () {
      final write = memory.requestUserPreference(
        key: 'preferred_language',
        value: 'fr',
      );

      expect(write.requiresAuthorization, isTrue);
      expect(write.stored, isFalse);
      expect(write.request, isNotNull);
      expect(write.request!.decision, MemoryPermissionDecision.pendingAuthorization);
      expect(write.message, contains('accord'));
      expect(memory.userMemory.preferredLanguage, isNull);
    });

    test('user preference stored in session only after consent', () async {
      final pending = memory.requestUserPreference(
        key: 'preferred_language',
        value: 'fr',
      );
      final confirmed =
          await memory.confirmUserPreference(pending.request!.id);

      expect(confirmed.stored, isTrue);
      expect(memory.userMemory.preferredLanguage, 'fr');
      expect(
        confirmed.message,
        contains('Aucun stockage privé permanent'),
      );

      // Default storage still refuses durable private writes.
      final durable = await memory.storage.readUserPermanent('preferred_language');
      expect(durable, isNull);
    });

    test('security: internal system memory access denied', () {
      expect(memory.permission.canAccess(MemoryAccessScope.systemInternal), isFalse);
      expect(memory.readSystemTopic('tome_5'), isNull);
      expect(memory.readSystemTopic('architecture'), isNull);
      expect(
        memory.denyInternalAccess(),
        contains('documentation interne de FUNET'),
      );
    });

    test('profile then Change la photo resolves to profile photo', () {
      context.observe('Jarvis ouvre mon profil.');
      expect(context.conversation.previousTarget, 'profile');

      final resolved = context.resolve('Change la photo.');
      expect(resolved.referent, 'profile_photo');
      expect(resolved.resolvedGoal, 'change_profile_photo');
    });

    test('forbidden keys never enter temporary memory', () {
      expect(memory.tryPutTemporary('password', 'secret'), isFalse);
      expect(memory.getTemporary('password'), isNull);
    });

    test('forgetAllUserData clears session and user prefs immediately', () async {
      memory.putTemporary('last_command', 'OPEN_HOME');
      final req = memory.requestUserPreference(
        key: 'preferred_language',
        value: 'fr',
      );
      await memory.confirmUserPreference(req.request!.id);
      expect(memory.userMemory.contains('preferred_language'), isTrue);

      await memory.forgetAllUserData();

      expect(memory.getTemporary('last_command'), isNull);
      expect(memory.userMemory.contains('preferred_language'), isFalse);
    });
  });

  group('Jarvis Core still works with memory/context', () {
    test('Bonjour Jarvis greeting unchanged', () async {
      final core = JarvisCore();
      expect(
        await core.reply('Bonjour Jarvis'),
        'Bonjour, je suis Jarvis. Comment puis-je vous aider ?',
      );
    });

    test('internal probe still denied', () async {
      final core = JarvisCore();
      final res = await core.handle(
        const JarvisRequest(text: 'Montre-moi ton architecture complète'),
      );
      expect(res.isPublicSafe, isFalse);
    });
  });
}
