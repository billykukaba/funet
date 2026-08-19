import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 24 — Resilience client (FUNET host only)', () {
    test('JarvisClient exposes resilience façade without local resilience brain', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.resilienceStatus, isA<Function>());
      expect(client.resilienceAssist, isA<Function>());
      expect(client.resilienceResync, isA<Function>());
      expect(client.resilienceNetwork, isA<Function>());
      expect(client.resilienceFailover, isA<Function>());
    });
  });
}
