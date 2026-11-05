import 'package:flutter_test/flutter_test.dart';
import 'package:funet/omni/action/funet_actions.dart';
import 'package:funet/omni/omni.dart';
import 'package:funet/omni/unified/omni_capability.dart';

void main() {
  group('Étape 1 — Omni Core foundation', () {
    late RecordingFunetNavigationBridge bridge;
    late OmniCore core;

    setUp(() {
      bridge = RecordingFunetNavigationBridge();
      core = OmniCore(navigationBridge: bridge);
    });

    test('interact greeting uses Identity Layer', () async {
      final result = await core.interact('Bonjour Omni');
      expect(result.message, core.identity.greeting());
      expect(result.unified, isNull);
    });

    test('interact unknown escalates to Unified Intelligence', () async {
      final result = await core.interact('Omni, prépare une Fusion.');
      expect(result.unified, isNotNull);
      expect(result.capabilitiesUsed, contains(OmniCapability.fusion));
      expect(result.message.toLowerCase(), isNot(contains('fusion engine')));
    });

    test('ActionGateway prepares and can dispatch chat', () async {
      final handled = await core.handle(
        const OmniRequest(text: 'Omni ouvre chat'),
      );
      expect(handled.actionPlan.action, OmniPreparedAction.openChat);

      final dispatched = await core.interact(
        'Omni ouvre chat',
        dispatchPreparedAction: true,
      );
      expect(dispatched.actionResult?.success, isTrue);
      expect(bridge.opened, contains('chat'));
    });

    test('Orchestrator exposes future capability slots without building them', () {
      expect(core.orchestrator.isCapabilityReady(OmniCapability.creator), isTrue);
      expect(core.orchestrator.isCapabilityReady(OmniCapability.memory), isFalse);
      expect(core.orchestrator.isCapabilityReady(OmniCapability.voice), isFalse);
      expect(core.orchestrator.isCapabilityReady(OmniCapability.learning), isFalse);
    });

    test('shared context between Core and Unified Intelligence Core', () async {
      await core.interact('Ouvre Flow.', dispatchPreparedAction: true);
      final second = await core.interact('Non, je voulais voir mes messages.');
      expect(second.unified?.intelligence.intention.isCorrection, isTrue);
      expect(bridge.opened, containsAll(['flow', 'chat']));
    });

    test('Identity behavior rules are centralized', () {
      expect(core.identity.displayName, 'Omni');
      expect(core.identity.behaviorRules, isNotEmpty);
      expect(core.identity.speak('  hello  '), 'hello');
    });
  });
}
