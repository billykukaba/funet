import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 16 — Self Correction client (FUNET host only)', () {
    test('JarvisClient exposes Correction façade without local engine', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.correctionDetect, isA<Function>());
      expect(client.correctionAssist, isA<Function>());
      expect(client.correctionFeedback, isA<Function>());
      expect(client.correctionDiagnose, isA<Function>());
      expect(client.correctionRecover, isA<Function>());
    });
  });
}
