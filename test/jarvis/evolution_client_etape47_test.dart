import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';

void main() {
  group('Étape 47 — Evolution client (FUNET host only)', () {
    test(
      'JarvisClient exposes evolution façade without local learning brain',
      () {
        final client = JarvisClient();
        expect(client.evolutionStatus, isA<Function>());
        expect(client.evolutionReport, isA<Function>());
        expect(client.evolutionPropose, isA<Function>());
        expect(client.evolutionAssist, isA<Function>());
      },
    );
  });
}
