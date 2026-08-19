import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 35 — Research client (FUNET host only)', () {
    test('JarvisClient exposes research façade without local research brain', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.researchStatus, isA<Function>());
      expect(client.researchRun, isA<Function>());
      expect(client.researchAssist, isA<Function>());
    });
  });
}
