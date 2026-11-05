import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/omni/widgets/omni_face_avatar.dart';

void main() {
  test('visemes follow the spoken text', () {
    final marks = omniVisemes('bonjour');
    expect(marks.first, 'rest');
    expect(marks, contains('M'));
    expect(marks, contains('O'));
    expect(marks.last, 'rest');
    expect(omniVisemes(''), isEmpty);
    expect(
      omniMouthMarks('bonjour', waveformVisemes: const ['rest'], speaking: true),
      ['rest'],
    );
    expect(omniMouthMarks('bonjour', speaking: false), isEmpty);
  });

  testWidgets('the face stays a yellow emoji across listen, speech and confirmation', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OmniFaceAvatar(showLabels: false)));
    expect(find.bySemanticsLabel('Visage OMNI sourire_paisible'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(
      home: OmniFaceAvatar(showLabels: false, listening: true),
    ));
    expect(find.bySemanticsLabel('Visage OMNI regard_attentif'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(
      home: OmniFaceAvatar(
        showLabels: false,
        speaking: true,
        speechText: 'bonjour',
      ),
    ));
    expect(find.bySemanticsLabel('Visage OMNI sourire_naturel'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(
      home: OmniFaceAvatar(
        showLabels: false,
        speaking: true,
        confirming: true,
        speechText: 'supprime',
      ),
    ));
    expect(find.bySemanticsLabel('Visage OMNI attentif'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(
      home: OmniFaceAvatar(showLabels: false, quality: 'minimal'),
    ));
    expect(find.bySemanticsLabel('Visage OMNI sourire_paisible'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
