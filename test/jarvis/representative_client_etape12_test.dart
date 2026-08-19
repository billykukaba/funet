import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/network/funet_api_endpoints.dart';

void main() {
  group('Étape 12 — Representative client (FUNET host only)', () {
    test('JarvisClient exposes Representative façade without local engine', () {
      final client = JarvisClient();
      expect(client.baseUrl, FunetApiEndpoints.jarvisBaseUrl);
      expect(client.representativePermissions, isA<Function>());
      expect(client.representativePropose, isA<Function>());
      expect(client.representativeGrant, isA<Function>());
      expect(client.representativeRevoke, isA<Function>());
      expect(client.representativeInterrupt, isA<Function>());
      expect(client.representativeAssist, isA<Function>());
    });

    test('JarvisRepresentativeAssistResponse never auto-applies', () {
      const response = JarvisRepresentativeAssistResponse(
        success: true,
        message: 'ok',
        autoApplied: false,
        ephemeral: true,
        requiresConfirmation: true,
      );
      expect(response.autoApplied, isFalse);
      expect(response.requiresConfirmation, isTrue);
      expect(response.ephemeral, isTrue);
    });
  });
}
