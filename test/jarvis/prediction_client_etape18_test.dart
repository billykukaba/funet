import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 18 — Command Prediction client (FUNET host only)', () {
    test('JarvisClient exposes Prediction façade without local engine', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.predictionPredict, isA<Function>());
      expect(client.predictionAssist, isA<Function>());
      expect(client.predictionFeedback, isA<Function>());
      expect(client.predictionPrefs, isA<Function>());
      expect(client.predictionPrepare, isA<Function>());
      expect(client.predictionHabits, isA<Function>());
    });
  });
}
