import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 30 — Mission client (FUNET host only)', () {
    test('JarvisClient exposes mission façade without local orchestration brain', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.missionStatus, isA<Function>());
      expect(client.missionStart, isA<Function>());
      expect(client.missionProgress, isA<Function>());
      expect(client.missionAssist, isA<Function>());
    });
  });
}
