import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 31 — Situational client (FUNET host only)', () {
    test('JarvisClient exposes situational façade without local awareness brain', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.situationalStatus, isA<Function>());
      expect(client.situationalSnapshot, isA<Function>());
      expect(client.situationalResolve, isA<Function>());
      expect(client.situationalAssist, isA<Function>());
    });
  });
}
