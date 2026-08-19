import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/theme/funet_messaging_tokens.dart';
import 'package:funet/core/widgets/funet_flow_bubble.dart';
import 'package:funet/core/widgets/funet_smart_input.dart';

void main() {
  test('softBreak préserve paragraphes et espaces exacts', () {
    const text = 'Bonjour\n\nComment vas-tu ?';
    expect(funetSoftBreakLongTokens(text), text);
    expect(funetSoftBreakLongTokens('a  b'), 'a  b');
    expect(funetSoftBreakLongTokens('ligne1\nligne2'), 'ligne1\nligne2');
  });

  testWidgets('bulle affiche le texte multi-lignes', (tester) async {
    const text = 'Bonjour\n\nComment vas-tu ?';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: FunetFlowBubble(
              message: FunetChatMessage(
                id: 't1',
                text: text,
                isMine: true,
                sentAt: DateTime(2026, 1, 1),
                type: FunetMessageType.text,
              ),
              showAvatar: false,
              showSenderName: false,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final datas = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data)
        .whereType<String>()
        .toList();
    expect(
      datas.any((d) => d.contains('Bonjour') && d.contains('Comment vas-tu')),
      isTrue,
    );
    expect(datas.any((d) => d.contains('\n\n')), isTrue);
  });

  testWidgets('compositeur : emoji visible avant Envoyer', (tester) async {
    final c = TextEditingController(text: 'hi');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FunetSmartInput(
            mode: FunetSmartInputMode.message,
            controller: c,
            onSubmit: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Emoji'), findsOneWidget);
    expect(find.byTooltip('Envoyer'), findsOneWidget);
  });

  test('tokens messagerie — géométrie signature', () {
    expect(FunetMessagingTokens.bubbleRadius, 18);
    expect(FunetMessagingTokens.messageLineHeight, greaterThan(1.4));
    expect(FunetMessagingTokens.composerActionSize, greaterThanOrEqualTo(40));
  });
}
