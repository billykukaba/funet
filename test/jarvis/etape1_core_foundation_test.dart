import 'package:flutter_test/flutter_test.dart';
import 'package:funet/jarvis/action/funet_actions.dart';
import 'package:funet/jarvis/jarvis.dart';
import 'package:funet/jarvis/unified/jarvis_capability.dart';

void main() {
  group('Étape 1 — Jarvis Core foundation', () {
    late RecordingFunetNavigationBridge bridge;
    late JarvisCore core;

    setUp(() {
      bridge = RecordingFunetNavigationBridge();
      core = JarvisCore(navigationBridge: bridge);
    });

    test('interact greeting uses Identity Layer', () async {
      final result = await core.interact('Bonjour Jarvis');
      expect(result.message, core.identity.greeting());
      expect(result.unified, isNull);
    });

    test('interact unknown escalates to Unified Intelligence', () async {
      final result = await core.interact('Jarvis, prépare une Fusion.');
      expect(result.unified, isNotNull);
      expect(result.capabilitiesUsed, contains(JarvisCapability.fusion));
      expect(result.message.toLowerCase(), isNot(contains('fusion engine')));
    });

    test('ActionGateway prepares and can dispatch chat', () async {
      final handled = await core.handle(
        const JarvisRequest(text: 'Jarvis ouvre chat'),
      );
      expect(handled.actionPlan.action, JarvisPreparedAction.openChat);

      final dispatched = await core.interact(
        'Jarvis ouvre chat',
        dispatchPreparedAction: true,
      );
      expect(dispatched.actionResult?.success, isTrue);
      expect(bridge.opened, contains('chat'));
    });

    test('Orchestrator exposes future capability slots without building them', () {
      expect(core.orchestrator.isCapabilityReady(JarvisCapability.creator), isTrue);
      expect(core.orchestrator.isCapabilityReady(JarvisCapability.memory), isFalse);
      expect(core.orchestrator.isCapabilityReady(JarvisCapability.voice), isFalse);
      expect(core.orchestrator.isCapabilityReady(JarvisCapability.learning), isFalse);
    });

    test('shared context between Core and Unified Intelligence Core', () async {
      await core.interact('Ouvre Flow.', dispatchPreparedAction: true);
      final second = await core.interact('Non, je voulais voir mes messages.');
      expect(second.unified?.intelligence.intention.isCorrection, isTrue);
      expect(bridge.opened, containsAll(['flow', 'chat']));
    });

    test('Identity behavior rules are centralized', () {
      expect(core.identity.displayName, 'Jarvis');
      expect(core.identity.behaviorRules, isNotEmpty);
      expect(core.identity.speak('  hello  '), 'hello');
    });
  });
}
