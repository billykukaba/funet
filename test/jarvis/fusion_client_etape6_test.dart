import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 6 — Fusion client (FUNET host only)', () {
    test('JarvisClient exposes Fusion façade without local intelligence', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.fusionSessionAnalyze, isA<Function>());
      expect(client.fusionAssist, isA<Function>());
      expect(client.fusionSummary, isA<Function>());
      expect(client.fusionCollaborate, isA<Function>());
    });

    test('JarvisFusionAssistResponse defaults to ephemeral', () {
      const response = JarvisFusionAssistResponse(
        success: true,
        message: 'ok',
        ephemeral: true,
        autoApplied: false,
      );
      expect(response.ephemeral, isTrue);
      expect(response.autoApplied, isFalse);
    });
  });
}
