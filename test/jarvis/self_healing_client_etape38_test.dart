import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 38 — Self-healing client (FUNET host only)', () {
    test('JarvisClient exposes self-healing façade without local heal brain', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.selfHealingStatus, isA<Function>());
      expect(client.selfHealingRun, isA<Function>());
      expect(client.selfHealingDetect, isA<Function>());
      expect(client.selfHealingAssist, isA<Function>());
    });
  });
}
