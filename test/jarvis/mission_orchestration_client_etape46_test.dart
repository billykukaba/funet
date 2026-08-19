import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';

void main() {
  group('Étape 46 — Mission orchestration client (FUNET host only)', () {
    test(
      'JarvisClient exposes mission-orchestration façade without local mission brain',
      () {
        final client = JarvisClient();
        expect(client.missionOrchestrationStatus, isA<Function>());
        expect(client.missionOrchestrationCreate, isA<Function>());
        expect(client.missionOrchestrationProgress, isA<Function>());
        expect(client.missionOrchestrationAssist, isA<Function>());
      },
    );
  });
}
