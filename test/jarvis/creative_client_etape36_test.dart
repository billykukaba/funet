import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 36 — Creative client (FUNET host only)', () {
    test('JarvisClient exposes creative façade without local creative brain', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.creativeStatus, isA<Function>());
      expect(client.creativeGenerate, isA<Function>());
      expect(client.creativeVariants, isA<Function>());
      expect(client.creativeAssist, isA<Function>());
    });
  });
}
