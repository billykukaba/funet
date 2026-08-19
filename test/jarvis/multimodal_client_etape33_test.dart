import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 33 — Multimodal client (FUNET host only)', () {
    test('JarvisClient exposes multimodal façade without local perception brain', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.multimodalStatus, isA<Function>());
      expect(client.multimodalResolve, isA<Function>());
      expect(client.multimodalAssist, isA<Function>());
    });
  });
}
