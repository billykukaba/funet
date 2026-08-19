import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_send_button.dart';
import 'package:funet/core/widgets/funet_smart_input.dart';

void main() {
  test('FunetSymbols.send est l’avion papier unique', () {
    expect(FunetSymbols.send, Icons.send_rounded);
    expect(FunetSymbols.sendPlane, Icons.send_rounded);
    expect(FunetSymbols.send, FunetSendIcon.iconData);
  });

  testWidgets('FunetSendButton utilise Icons.send_rounded', (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FunetSendButton(
            onPressed: () => pressed = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.send_rounded), findsOneWidget);
    expect(find.byType(FunetSendButton), findsOneWidget);

    await tester.tap(find.byType(FunetSendButton));
    await tester.pump();
    expect(pressed, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FunetSmartInput affiche FunetSendButton quand texte non vide',
      (tester) async {
    final controller = TextEditingController(text: 'bonjour');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FunetSmartInput(
            mode: FunetSmartInputMode.message,
            controller: controller,
            enableVoice: false,
            onEmptyAction: () {},
            onSubmit: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(FunetSendButton), findsOneWidget);
    expect(find.byIcon(Icons.send_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('aucune icône Symbols.send résiduelle dans FunetIcon send',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FunetIcon(FunetSymbols.send),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.send_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
