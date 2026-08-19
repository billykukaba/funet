import 'package:flutter_test/flutter_test.dart';
import 'package:jarvis_sdk/action/command_registry.dart';
import 'package:funet/core/jarvis/integration/funet_jarvis_compat.dart';
import 'package:jarvis_sdk/agents/agent_contract.dart';
import 'package:jarvis_sdk/intelligence/intelligence.dart';

void main() {
  group('Jarvis Intelligence Layer', () {
    late RecordingFunetNavigationBridge bridge;
    late IntelligenceLayer layer;

    setUp(() {
      bridge = RecordingFunetNavigationBridge();
      layer = IntelligenceLayer(navigationBridge: bridge);
    });

    test('conférence demain → intention Fusion + plan', () async {
      final result = await layer.process(
        'Je veux organiser une conférence demain.',
        detail: ResponseDetail.detailed,
      );

      expect(result.intention.domain, IntentionDomain.fusion);
      expect(result.intention.suggestedAgent?.displayName, 'Fusion Engine');
      expect(result.plan.steps.length, greaterThanOrEqualTo(4));
      expect(result.message.toLowerCase(), contains('plan'));
      expect(result.published, isFalse);
      expect(result.agentResult?.agentId?.code, 'FUSION_ENGINE');
    });

    test('ouvre Flow puis correction messages → Chat', () async {
      final first = await layer.process('Ouvre Flow.');
      expect(first.intention.suggestedCommand, HostCommandId.openFlow);
      expect(bridge.opened, contains('flow'));

      final second = await layer.process(
        'Non, je voulais voir mes messages.',
      );
      expect(second.intention.isCorrection, isTrue);
      expect(second.intention.suggestedCommand, HostCommandId.openChat);
      expect(second.intention.correctedFrom, 'flow');
      expect(bridge.opened, contains('chat'));
      expect(second.message.toLowerCase(), contains('adapte'));
    });

    test('publie ce contenu → confirmation, pas d\'auto-publish', () async {
      final result = await layer.process('Publie ce contenu.');

      expect(result.intention.domain, IntentionDomain.sensitivePublish);
      expect(result.requiresConfirmation, isTrue);
      expect(result.decision.confirmationPrompt, contains('publier'));
      expect(result.message, contains('Voulez-vous publier maintenant'));
      expect(result.published, isFalse);
      expect(result.decision.autoExecute, isFalse);

      final confirmed =
          await layer.confirmPendingPublish(userAccepted: true);
      expect(confirmed.published, isFalse);
      expect(confirmed.message, contains('publié automatiquement'));
    });
  });
}
