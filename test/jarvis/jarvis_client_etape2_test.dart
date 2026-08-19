import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 2 — JarvisClient public façade', () {
    test('exposes Integration base URL from FunetApiEndpoints', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
    });

    test('CLARIFY is not an executable FUNET command', () {
      const response = JarvisCommandResponse(
        success: true,
        action: JarvisActions.clarify,
        message: 'Peux-tu préciser ?',
        payload: {},
      );
      expect(response.isExecutableCommand, isFalse);
    });

    test('OPEN_HOME remains executable', () {
      const response = JarvisCommandResponse(
        success: true,
        action: JarvisActions.openHome,
        message: 'J\'ouvre Home.',
        payload: {},
      );
      expect(response.isExecutableCommand, isTrue);
    });
  });
}
