import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 20 — Goal planning client (FUNET host only)', () {
    test('JarvisClient exposes goal planning façade without local planner', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.goalsUnderstand, isA<Function>());
      expect(client.goalsValidate, isA<Function>());
      expect(client.goalsRunStart, isA<Function>());
      expect(client.goalsRunStatus, isA<Function>());
      expect(client.goalsRunPause, isA<Function>());
      expect(client.goalsRunResume, isA<Function>());
      expect(client.goalsRunInterrupt, isA<Function>());
      expect(client.goalsRunAdvance, isA<Function>());
      expect(client.goalsRunRecover, isA<Function>());
      expect(client.goalsConflicts, isA<Function>());
    });
  });
}
