import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 25 — Resource Optimization client (FUNET host only)', () {
    test('JarvisClient exposes optimize façade without local optimization brain', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.optimizeStatus, isA<Function>());
      expect(client.optimizeAssist, isA<Function>());
      expect(client.optimizeRoute, isA<Function>());
      expect(client.optimizeReport, isA<Function>());
    });
  });
}
