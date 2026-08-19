import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 15 — Context Memory client (FUNET host only)', () {
    test('JarvisClient exposes Context Memory façade without local store', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.fetchMemoryContext, isA<Function>());
      expect(client.searchMemory, isA<Function>());
      expect(client.listMemoryItems, isA<Function>());
      expect(client.forgetMemoryItem, isA<Function>());
      expect(client.memoryAssist, isA<Function>());
      expect(client.wipeMemory, isA<Function>());
    });
  });
}
