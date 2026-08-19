import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 2 — Memory client (FUNET host only)', () {
    test('JarvisClient exposes memory façade without local intelligence', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      // Methods exist for Core Memory API — no local store in FUNET.
      expect(client.reportMemoryEvent, isA<Function>());
      expect(client.fetchMemoryContext, isA<Function>());
      expect(client.wipeMemory, isA<Function>());
    });
  });
}
