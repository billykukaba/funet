import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/omni/omni_creative_client.dart';
import 'package:funet/features/omni/presentation/omni_creative_studio_page.dart';

void main() {
  test('creative client uses the OMNI job contract', () {
    expect(OmniCreativeClient.projectsPath, '/omni/creative/projects');
    expect(OmniCreativeClient.jobsPath, '/omni/creative/jobs');
    expect(
      OmniCreativeClient.jobBody('project_1', autoRun: false),
      {'project_id': 'project_1', 'auto_run': false},
    );
  });

  testWidgets('studio explains that no frames are rendered', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OmniCreativeStudioPage()));
    expect(find.textContaining('photoréalisme'), findsOneWidget);
    expect(find.text('Préparer le plan'), findsOneWidget);
    expect(find.textContaining('modèle vidéo'), findsOneWidget);
  });
}
