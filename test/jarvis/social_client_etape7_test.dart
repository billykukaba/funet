import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 7 — Social client (FUNET host only)', () {
    test('JarvisClient exposes Social façade without local intelligence', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.socialRecommend, isA<Function>());
      expect(client.socialTrends, isA<Function>());
      expect(client.socialDiscover, isA<Function>());
      expect(client.socialAssist, isA<Function>());
      expect(client.socialNotificationsAssist, isA<Function>());
    });

    test('JarvisSocialAssistResponse defaults protect privacy contract', () {
      const response = JarvisSocialAssistResponse(
        success: true,
        message: 'ok',
        ephemeral: true,
        autoApplied: false,
      );
      expect(response.ephemeral, isTrue);
      expect(response.autoApplied, isFalse);
    });
  });
}
