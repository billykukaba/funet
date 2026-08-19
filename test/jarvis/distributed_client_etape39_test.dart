import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 39 — Distributed client (FUNET host only)', () {
    test('JarvisClient exposes distributed façade without local continuity brain', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.distributedStatus, isA<Function>());
      expect(client.distributedContinuity, isA<Function>());
      expect(client.distributedReconnect, isA<Function>());
      expect(client.distributedAssist, isA<Function>());
    });
  });
}
