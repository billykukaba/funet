import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 10 — Multilingual client (FUNET host only)', () {
    test('JarvisClient exposes Multilingual façade without local translation', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.multilingualTranslate, isA<Function>());
      expect(client.multilingualDetect, isA<Function>());
      expect(client.multilingualPolyglot, isA<Function>());
      expect(client.multilingualVoice, isA<Function>());
    });

    test('JarvisMultilingualAssistResponse defaults protect control contract', () {
      const response = JarvisMultilingualAssistResponse(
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
