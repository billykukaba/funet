import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 17 — Decision Assistant client (FUNET host only)', () {
    test('JarvisClient exposes Decision façade without local engine', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.decisionAssist, isA<Function>());
      expect(client.decisionRecommend, isA<Function>());
      expect(client.decisionOptions, isA<Function>());
      expect(client.decisionExplain, isA<Function>());
      expect(client.decisionChoose, isA<Function>());
      expect(client.decisionFeedback, isA<Function>());
    });
  });
}
