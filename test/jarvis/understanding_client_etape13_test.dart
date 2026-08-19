import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 13 — Understanding client (FUNET host only)', () {
    test('JarvisClient exposes Understanding façade without local NLU', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.understandingAnalyze, isA<Function>());
      expect(client.understandingResolve, isA<Function>());
      expect(client.understandingAssist, isA<Function>());
      expect(client.understandingLearn, isA<Function>());
    });

    test('JarvisUnderstandingAssistResponse never auto-applies', () {
      const response = JarvisUnderstandingAssistResponse(
        success: true,
        message: 'ok',
        correctedText: 'ouvre chat',
        confidenceLevel: 'high',
        autoApplied: false,
      );
      expect(response.autoApplied, isFalse);
      expect(response.correctedText, 'ouvre chat');
    });
  });
}
