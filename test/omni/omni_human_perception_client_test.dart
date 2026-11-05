import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/omni/omni_human_perception_client.dart';
import 'package:funet/features/omni/presentation/omni_perception_control_page.dart';

void main() {
  test('refused permission drops capture before the request leaves the device', () {
    final body = OmniHumanPerceptionClient.perceiveBody(
      userId: 'funet',
      consents: const {
        'camera': 'DENIED',
        'microphone': 'NOT_REQUESTED',
        'vital': 'REVOKED',
      },
      vision: const {'image_ref': 'secret-frame'},
      audio: const {'samples': [0.2]},
      vitals: const {'optical_samples': [1, 2, 3]},
    );

    expect(body.containsKey('vision'), isFalse);
    expect(body.containsKey('audio'), isFalse);
    expect(body.containsKey('vitals'), isFalse);
    expect(body['user_id'], 'funet');
  });

  test('granted microphone keeps only the authorized audio payload', () {
    final body = OmniHumanPerceptionClient.perceiveBody(
      userId: 'funet',
      consents: const {'microphone': 'GRANTED', 'camera': 'EXPIRED'},
      audio: const {'transcript': 'bonjour'},
      vision: const {'image_ref': 'frame'},
    );

    expect(body['audio'], {'transcript': 'bonjour'});
    expect(body.containsKey('vision'), isFalse);
  });

  testWidgets('sensor states stay visible and capture is not started', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OmniPerceptionControlPage()));
    expect(find.text('Caméra'), findsOneWidget);
    expect(find.text('Microphone'), findsOneWidget);
    expect(find.text('Signaux vitaux'), findsOneWidget);
    expect(find.text('État : NOT_REQUESTED'), findsWidgets);
    expect(find.textContaining('non lancée'), findsOneWidget);
  });
}
