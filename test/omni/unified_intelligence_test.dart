import 'package:flutter_test/flutter_test.dart';
import 'package:funet/omni/action/funet_actions.dart';
import 'package:funet/omni/intelligence/intention_analyzer.dart';
import 'package:funet/omni/intelligence/response_strategy.dart';
import 'package:funet/omni/unified/omni_capability.dart';
import 'package:funet/omni/unified/omni_unified_intelligence.dart';
import 'package:funet/omni/intelligence/intelligence_layer.dart';

void main() {
  group('Omni Unified Intelligence', () {
    late RecordingFunetNavigationBridge bridge;
    late OmniUnifiedIntelligence omni;

    setUp(() {
      bridge = RecordingFunetNavigationBridge();
      omni = OmniUnifiedIntelligence(
        intelligence: IntelligenceLayer(navigationBridge: bridge),
      );
    });

    test('aide-moi à créer un Flow → une seule voix OMNI (Creator)', () async {
      final reply = await omni.respond(
        'Omni, aide-moi à créer un Flow.',
      );

      expect(reply.intelligence.intention.domain, IntentionDomain.creator);
      expect(reply.capabilitiesUsed, contains(OmniCapability.creator));
      expect(reply.message.toLowerCase(), isNot(contains('creator engine')));
      expect(reply.message.toLowerCase(), isNot(contains('social knowledge')));
      expect(reply.message.isNotEmpty, isTrue);
    });

    test('prépare une Fusion → capacité Fusion, voix OMNI', () async {
      final reply = await omni.respond('Omni, prépare une Fusion.');

      expect(reply.intelligence.intention.domain, IntentionDomain.fusion);
      expect(reply.capabilitiesUsed, contains(OmniCapability.fusion));
      expect(reply.message.toLowerCase(), isNot(contains('fusion engine')));
    });

    test('analyse mon audience → capacité Social, voix OMNI', () async {
      final reply = await omni.respond('Omni, analyse mon audience.');

      expect(reply.intelligence.intention.domain, IntentionDomain.social);
      expect(reply.capabilitiesUsed, contains(OmniCapability.social));
      expect(reply.message.toLowerCase(), isNot(contains('social knowledge engine')));
    });

    test('toOmniVoice strips internal branding', () {
      final strategy = ResponseStrategy();
      expect(
        strategy.toOmniVoice('Creator Engine prêt. Je peux proposer une idée.'),
        'Je peux proposer une idée.',
      );
      expect(
        strategy.toOmniVoice('Vision Engine — Image Analyzer : scène claire'),
        'scène claire',
      );
    });

    test('shared memory context across turns', () async {
      await omni.respond('Omni ouvre Flow.');
      final second = await omni.respond('Non, je voulais voir mes messages.');
      expect(second.intelligence.intention.isCorrection, isTrue);
      expect(bridge.opened, containsAll(['flow', 'chat']));
    });
  });
}
