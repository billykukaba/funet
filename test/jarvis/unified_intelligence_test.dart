import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/integration/funet_jarvis_compat.dart';
import 'package:jarvis_sdk/intelligence/intention_analyzer.dart';
import 'package:jarvis_sdk/intelligence/response_strategy.dart';
import 'package:jarvis_sdk/unified/jarvis_capability.dart';
import 'package:jarvis_sdk/unified/jarvis_unified_intelligence.dart';
import 'package:jarvis_sdk/intelligence/intelligence_layer.dart';

void main() {
  group('Jarvis Unified Intelligence', () {
    late RecordingFunetNavigationBridge bridge;
    late JarvisUnifiedIntelligence jarvis;

    setUp(() {
      bridge = RecordingFunetNavigationBridge();
      jarvis = JarvisUnifiedIntelligence(
        intelligence: IntelligenceLayer(navigationBridge: bridge),
      );
    });

    test('aide-moi à créer un Flow → une seule voix JARVIS (Creator)', () async {
      final reply = await jarvis.respond(
        'Jarvis, aide-moi à créer un Flow.',
      );

      expect(reply.intelligence.intention.domain, IntentionDomain.creator);
      expect(reply.capabilitiesUsed, contains(JarvisCapability.creator));
      expect(reply.message.toLowerCase(), isNot(contains('creator engine')));
      expect(reply.message.toLowerCase(), isNot(contains('social knowledge')));
      expect(reply.message.isNotEmpty, isTrue);
    });

    test('prépare une Fusion → capacité Fusion, voix JARVIS', () async {
      final reply = await jarvis.respond('Jarvis, prépare une Fusion.');

      expect(reply.intelligence.intention.domain, IntentionDomain.fusion);
      expect(reply.capabilitiesUsed, contains(JarvisCapability.fusion));
      expect(reply.message.toLowerCase(), isNot(contains('fusion engine')));
    });

    test('analyse mon audience → capacité Social, voix JARVIS', () async {
      final reply = await jarvis.respond('Jarvis, analyse mon audience.');

      expect(reply.intelligence.intention.domain, IntentionDomain.social);
      expect(reply.capabilitiesUsed, contains(JarvisCapability.social));
      expect(reply.message.toLowerCase(), isNot(contains('social knowledge engine')));
    });

    test('toJarvisVoice strips internal branding', () {
      final strategy = ResponseStrategy();
      expect(
        strategy.toJarvisVoice('Creator Engine prêt. Je peux proposer une idée.'),
        'Je peux proposer une idée.',
      );
      expect(
        strategy.toJarvisVoice('Vision Engine — Image Analyzer : scène claire'),
        'scène claire',
      );
    });

    test('shared memory context across turns', () async {
      await jarvis.respond('Jarvis ouvre Flow.');
      final second = await jarvis.respond('Non, je voulais voir mes messages.');
      expect(second.intelligence.intention.isCorrection, isTrue);
      expect(bridge.opened, containsAll(['flow', 'chat']));
    });
  });
}
