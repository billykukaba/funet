import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 27 — Predictive Intelligence client (FUNET host only)', () {
    test('JarvisClient exposes predictive façade without local prediction brain', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.predictiveStatus, isA<Function>());
      expect(client.predictivePredict, isA<Function>());
      expect(client.predictiveAssist, isA<Function>());
      expect(client.predictiveFeedback, isA<Function>());
    });
  });
}
