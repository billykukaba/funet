import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/widgets/funet_flow_bubble.dart';

FunetChatMessage _msg(
  String text, {
  bool mine = false,
  FunetMessageType type = FunetMessageType.text,
  String? replyPreview,
  String? replyAuthor,
}) {
  return FunetChatMessage(
    id: 't-${text.hashCode}-$type',
    text: text,
    isMine: mine,
    sentAt: DateTime(2026, 8, 2, 14, 30),
    type: type,
    status: FunetMessageStatus.sent,
    replyPreview: replyPreview,
    replyAuthor: replyAuthor,
  );
}

Widget _wrap(Widget child, {double width = 390}) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: width,
        height: 8000,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: child,
          ),
        ),
      ),
    ),
  );
}

Future<void> _expectNoOverflow(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  expect(tester.takeException(), isNull);
}

void main() {
  setUp(() {
    FunetBackgroundStore.instance;
  });

  testWidgets('short message stays compact without overflow', (tester) async {
    await tester.pumpWidget(
      _wrap(
        FunetFlowBubble(
          message: _msg('salut !'),
          showAvatar: true,
          showSenderName: true,
          senderName: 'neville k',
          senderOnline: true,
        ),
      ),
    );
    await _expectNoOverflow(tester);
  });

  testWidgets('50 and 100 line messages grow vertically only', (tester) async {
    final fifty = List.generate(50, (i) => 'Ligne numéro ${i + 1} du message.').join('\n');
    final hundred =
        List.generate(100, (i) => 'Paragraphe ${i + 1} — texte long de test.').join('\n');

    await tester.pumpWidget(
      _wrap(
        Column(
          children: [
            FunetFlowBubble(
              message: _msg(fifty),
              showAvatar: true,
              showSenderName: true,
              senderName: 'billy',
            ),
            FunetFlowBubble(
              message: _msg(hundred, mine: true),
              showAvatar: true,
              showSenderName: true,
              senderName: 'moi',
            ),
          ],
        ),
      ),
    );
    await _expectNoOverflow(tester);

    final screenW = tester.getSize(find.byType(Scaffold)).width;
    final bubbleFinder = find.byType(FunetFlowBubble);
    expect(bubbleFinder, findsNWidgets(2));
    for (var i = 0; i < 2; i++) {
      final size = tester.getSize(bubbleFinder.at(i));
      expect(size.width, lessThanOrEqualTo(screenW * 0.85));
      expect(size.height, greaterThan(200));
    }
  });

  testWidgets('long URL and unbreakable token wrap', (tester) async {
    await tester.pumpWidget(
      _wrap(
        FunetFlowBubble(
          message: _msg(
            'voir https://example.com/very/long/path/without/spaces/ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789',
          ),
          showAvatar: true,
          showSenderName: true,
          senderName: 'link',
        ),
        width: 320,
      ),
    );
    await _expectNoOverflow(tester);
  });

  testWidgets('image video file reply stay inside bubble', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Column(
          children: [
            FunetFlowBubble(
              message: _msg(
                'photo.jpg',
                type: FunetMessageType.image,
              ),
              showAvatar: true,
              showSenderName: true,
              senderName: 'media',
            ),
            FunetFlowBubble(
              message: _msg(
                'clip.mp4',
                type: FunetMessageType.video,
                mine: true,
              ),
              showAvatar: true,
              showSenderName: true,
              senderName: 'moi',
            ),
            FunetFlowBubble(
              message: _msg(
                'rapport-final-très-long-nom-de-fichier.pdf',
                type: FunetMessageType.file,
              ),
              showAvatar: true,
              showSenderName: true,
              senderName: 'docs',
            ),
            FunetFlowBubble(
              message: _msg(
                'ok je réponds avec un texte un peu plus long pour vérifier',
                replyAuthor: 'neville',
                replyPreview:
                    'citation très longue ' * 8 +
                    'https://example.com/aaaaabbbbbcccccdddddeeeee',
              ),
              showAvatar: true,
              showSenderName: true,
              senderName: 'reply',
            ),
          ],
        ),
        width: 360,
      ),
    );
    await _expectNoOverflow(tester);
  });

  testWidgets('responsive widths 320–1200 no overflow', (tester) async {
    final long = 'emoji 😀🔥 ' * 40 + '\n' + ('bloc\n' * 20);
    for (final w in <double>[320, 390, 768, 1200]) {
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              FunetFlowBubble(
                message: _msg(long),
                showAvatar: true,
                showSenderName: true,
                senderName: 'test user',
              ),
              FunetFlowBubble(
                message: _msg(long, mine: true),
                showAvatar: true,
                showSenderName: true,
                senderName: 'moi',
              ),
            ],
          ),
          width: w,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
  });
}
