import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/omni/omni_sovereign_client.dart';
import 'package:funet/features/omni/presentation/omni_mission_page.dart';

void main() {
  test('mission body does not grant an external action', () {
    final body = OmniSovereignClient.missionBody(userId: 'funet', goal: 'Prépare le dossier.');
    expect(body['grants'], isEmpty);
    expect(body['confirm'], isFalse);
    expect(OmniSovereignClient.missionsPath, '/omni/sovereign/missions');
  });

  test('focus event can suppress proactive content', () {
    final body = OmniSovereignClient.eventBody(
      userId: 'funet',
      type: 'NEW_MESSAGE',
      screen: 'chat',
      focus: true,
    );
    expect(body['focus'], isTrue);
    expect(body.containsKey('message'), isFalse);
  });

  testWidgets('mission page states that it does not publish', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OmniMissionPage()));
    expect(find.textContaining('ne publie rien'), findsOneWidget);
    expect(find.text('Lancer la mission'), findsOneWidget);
  });
}
