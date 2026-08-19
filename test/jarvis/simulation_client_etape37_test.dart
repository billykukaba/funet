import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 37 — Simulation client (FUNET host only)', () {
    test('JarvisClient exposes simulation façade without local twin brain', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.simulationStatus, isA<Function>());
      expect(client.simulationRun, isA<Function>());
      expect(client.simulationCompare, isA<Function>());
      expect(client.simulationAssist, isA<Function>());
    });
  });
}
