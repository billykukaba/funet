import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 4 — Action Engine client (FUNET host only)', () {
    test('JarvisClient exposes action façade without local decision engine', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.fetchActionCatalog, isA<Function>());
      expect(client.resolveAction, isA<Function>());
      expect(client.reportActionResult, isA<Function>());
    });

    test('JarvisActions covers Advanced Action Engine codes', () {
      expect(JarvisActions.goBack, 'GO_BACK');
      expect(JarvisActions.cancelAction, 'CANCEL_ACTION');
      expect(JarvisActions.openNotifications, 'OPEN_NOTIFICATIONS');
      expect(JarvisActions.openSettings, 'OPEN_SETTINGS');
      expect(JarvisActions.logout, 'LOGOUT');
    });
  });
}
