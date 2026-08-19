import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 28 — World Model client (FUNET host only)', () {
    test('JarvisClient exposes world-model façade without local world brain', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.worldModelStatus, isA<Function>());
      expect(client.worldModelSnapshot, isA<Function>());
      expect(client.worldModelResolve, isA<Function>());
      expect(client.worldModelAssist, isA<Function>());
    });
  });
}
