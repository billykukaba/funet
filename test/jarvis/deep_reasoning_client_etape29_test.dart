import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 29 — Deep Reasoning client (FUNET host only)', () {
    test('JarvisClient exposes deep-reasoning façade without local reasoning brain', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.deepReasoningStatus, isA<Function>());
      expect(client.deepReasoningReason, isA<Function>());
      expect(client.deepReasoningWhatIf, isA<Function>());
      expect(client.deepReasoningAssist, isA<Function>());
    });
  });
}
