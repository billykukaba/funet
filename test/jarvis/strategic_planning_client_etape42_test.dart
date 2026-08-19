import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/client/jarvis_client.dart';

void main() {
  group('Étape 42 — Strategic planning client (FUNET host only)', () {
    test(
      'JarvisClient exposes strategic-planning façade without local planner brain',
      () {
        final client = JarvisClient();
        expect(client.strategicPlanningStatus, isA<Function>());
        expect(client.strategicPlanningUnderstand, isA<Function>());
        expect(client.strategicPlanningPlan, isA<Function>());
        expect(client.strategicPlanningAssist, isA<Function>());
      },
    );
  });
}
