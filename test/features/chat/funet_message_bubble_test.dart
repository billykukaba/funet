import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_chat_bubble_border.dart';
import 'package:funet/core/widgets/funet_flow_bubble.dart';
import 'package:funet/core/widgets/funet_voice_player.dart';
import 'package:funet/features/chat/presentation/widgets/funet_message_bubble.dart';
import 'package:funet/features/chat/presentation/widgets/funet_premium_message_bubble.dart';
import 'package:funet/features/chat/theme/funet_conversation_themes.dart';

const _boundaryKey = ValueKey('bubble-boundary');

Widget _host(
  Widget child, {
  Size size = const Size(390, 844),
}) {
  return MediaQuery(
    data: MediaQueryData(size: size),
    child: MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.transparent,
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [child],
          ),
        ),
      ),
    ),
  );
}

Widget _bubble(
  String text, {
  FunetMessageBubbleSide side = FunetMessageBubbleSide.left,
  FunetConversationTheme theme = FunetConversationThemes.funetBlue,
  double? maxWidth,
}) {
  return FunetMessageBubble(
    side: side,
    theme: theme,
    maxWidth: maxWidth,
    child: Text(text, style: const TextStyle(fontSize: 15.5, height: 1.28)),
  );
}

Finder get _shell => find.descendant(
      of: find.byType(FunetPremiumMessageBubble),
      matching: find.byType(ClipPath),
    );

Size _bubbleSize(WidgetTester tester) => tester.getSize(_shell.last);

FunetChatBubbleClipper _clipper(WidgetTester tester) {
  final clip = tester.widget<ClipPath>(_shell.last);
  return clip.clipper! as FunetChatBubbleClipper;
}

Future<ui.Image> _capture(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundaryKey),
  );
  late ui.Image image;
  await tester.runAsync(() async {
    image = await boundary.toImage();
  });
  return image;
}

Future<Color> _pixel(WidgetTester tester, ui.Image image, int x, int y) async {
  late ByteData? data;
  await tester.runAsync(() async {
    data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  });
  final i = (y * image.width + x) * 4;
  return Color.fromARGB(
    data!.getUint8(i + 3),
    data!.getUint8(i),
    data!.getUint8(i + 1),
    data!.getUint8(i + 2),
  );
}

Future<void> _expectRoundedCorners(WidgetTester tester) async {
  final rect = tester.getRect(_shell);
  final origin = tester.getTopLeft(find.byKey(_boundaryKey));
  final image = await _capture(tester);
  final left = (rect.left - origin.dx).round();
  final right = (rect.right - origin.dx).round() - 1;
  final top = (rect.top - origin.dy).round();
  final leftCorner = await _pixel(tester, image, left, top);
  final rightCorner = await _pixel(tester, image, right, top);
  final inside = await _pixel(tester, image, left + 16, top + 14);
  expect(leftCorner.a, lessThan(0.2));
  expect(rightCorner.a, lessThan(0.2));
  expect(inside.a, greaterThan(0.5));
}

void main() {
  group('FunetMessageBubble — largeur / hauteur adaptatives', () {
    testWidgets('1. message très court', (tester) async {
      await tester.pumpWidget(_host(_bubble('k')));
      final s = _bubbleSize(tester);
      expect(s.width, lessThan(80));
      expect(s.width, greaterThan(20));
      final clipper = _clipper(tester);
      expect(clipper.radius, 19);
      expect(clipper.showTail, isTrue);
      expect(clipper.isMine, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('2-4. 1 mot < 2–3 mots < 1 ligne', (tester) async {
      await tester.pumpWidget(_host(_bubble('Salut')));
      final one = _bubbleSize(tester);
      await tester.pumpWidget(_host(_bubble('On se voit')));
      final few = _bubbleSize(tester);
      // Police de test : 1 glyphe = 1 em → 17 caractères tiennent sur 1 ligne.
      await tester.pumpWidget(_host(_bubble('On se voit demain')));
      final line = _bubbleSize(tester);

      expect(one.width, lessThan(few.width));
      expect(few.width, lessThan(line.width));
      expect(one.height, closeTo(few.height, 0.5));
      expect(few.height, closeTo(line.height, 0.5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('5-7. 2 lignes / plusieurs lignes / très long', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_host(_bubble('Une seule ligne')));
      final single = _bubbleSize(tester);

      await tester.pumpWidget(
        _host(_bubble('Première ligne du message\nDeuxième ligne')),
      );
      final two = _bubbleSize(tester);

      await tester.pumpWidget(
        _host(_bubble('Ligne 1\nLigne 2\nLigne 3\nLigne 4\nLigne 5')),
      );
      final many = _bubbleSize(tester);

      final longText = List.filled(60, 'message long FUNET').join(' ');
      await tester.pumpWidget(_host(_bubble(longText)));
      final long = _bubbleSize(tester);

      expect(two.height, greaterThan(single.height));
      expect(many.height, greaterThan(two.height));
      expect(long.height, greaterThan(many.height));
      expect(long.width, closeTo((390 - 24) * 0.78, 1));
      expect(find.text(longText), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('8-9. emoji + Unicode', (tester) async {
      await tester.pumpWidget(_host(_bubble('🔥😂👍🏽❤️')));
      expect(find.text('🔥😂👍🏽❤️'), findsOneWidget);
      expect(tester.takeException(), isNull);

      const unicode = 'Ça va ? 你好 مرحبا Привет ñ ü é — “FUNET”';
      await tester.pumpWidget(_host(_bubble(unicode)));
      expect(find.text(unicode), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('FunetMessageBubble — côté, pointe fine', () {
    testWidgets('10. reçu : aligné gauche, coins arrondis', (tester) async {
      await tester.pumpWidget(
        _host(
          RepaintBoundary(
            key: _boundaryKey,
            child: _bubble('Reçu', maxWidth: 220),
          ),
        ),
      );
      final premium = tester.widget<FunetPremiumMessageBubble>(
        find.byType(FunetPremiumMessageBubble),
      );
      expect(premium.isMine, isFalse);
      expect(premium.radius, 19);
      expect(premium.showTail, isTrue);
      expect(_clipper(tester).isMine, isFalse);
      expect(_clipper(tester).showTail, isTrue);
      final align = tester.widget<Align>(
        find.descendant(
          of: find.byType(FunetPremiumMessageBubble),
          matching: find.byType(Align),
        ),
      );
      expect(align.alignment, Alignment.centerLeft);
      await _expectRoundedCorners(tester);
    });

    testWidgets('11. envoyé : aligné droite, pointe basse droite',
        (tester) async {
      await tester.pumpWidget(
        _host(
          RepaintBoundary(
            key: _boundaryKey,
            child: _bubble(
              'Envoyé',
              side: FunetMessageBubbleSide.right,
              maxWidth: 220,
            ),
          ),
        ),
      );
      final premium = tester.widget<FunetPremiumMessageBubble>(
        find.byType(FunetPremiumMessageBubble),
      );
      expect(premium.isMine, isTrue);
      expect(_clipper(tester).isMine, isTrue);
      final align = tester.widget<Align>(
        find.descendant(
          of: find.byType(FunetPremiumMessageBubble),
          matching: find.byType(Align),
        ),
      );
      expect(align.alignment, Alignment.centerRight);
      await _expectRoundedCorners(tester);
    });

    testWidgets('géométrie clipper identique petit / long message',
        (tester) async {
      await tester.pumpWidget(_host(_bubble('ok')));
      final small = _clipper(tester);
      await tester.pumpWidget(
        _host(_bubble(List.filled(20, 'long').join(' '))),
      );
      final long = _clipper(tester);
      expect(long.radius, small.radius);
      expect(long.showTail, small.showTail);
      expect(long.isMine, small.isMine);
      expect(long.radius, 19);
    });
  });

  group('FunetMessageBubbleContent — heure + statut', () {
    testWidgets('12. timestamp affiché', (tester) async {
      await tester.pumpWidget(
        _host(
          const FunetMessageBubble(
            side: FunetMessageBubbleSide.left,
            theme: FunetConversationThemes.funetBlue,
            child: FunetMessageBubbleContent(text: 'Hello', time: '14:32'),
          ),
        ),
      );
      expect(find.text('14:32'), findsOneWidget);
      expect(find.byIcon(Icons.done_all_rounded), findsNothing);
    });

    testWidgets('13. double coche lu / simple coche', (tester) async {
      await tester.pumpWidget(
        _host(
          const FunetMessageBubble(
            side: FunetMessageBubbleSide.right,
            theme: FunetConversationThemes.funetBlue,
            child: FunetMessageBubbleContent(
              text: 'Vu',
              time: '09:01',
              isMine: true,
              isRead: true,
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.done_all_rounded), findsOneWidget);

      await tester.pumpWidget(
        _host(
          const FunetMessageBubble(
            side: FunetMessageBubbleSide.right,
            theme: FunetConversationThemes.funetBlue,
            child: FunetMessageBubbleContent(
              text: 'Envoyé',
              time: '09:02',
              isMine: true,
            ),
          ),
        ),
      );
      expect(find.byIcon(Icons.done_rounded), findsOneWidget);
    });
  });

  group('14-18. les 5 thèmes — même géométrie, couleurs = tokens', () {
    for (final theme in FunetConversationThemes.all) {
      testWidgets('thème ${theme.name}', (tester) async {
        for (final side in FunetMessageBubbleSide.values) {
          await tester.pumpWidget(
            _host(
              RepaintBoundary(
                key: _boundaryKey,
                child: FunetMessageBubble(
                  side: side,
                  theme: theme,
                  maxWidth: 200,
                  child: const SizedBox(width: 140, height: 40),
                ),
              ),
            ),
          );
          final premium = tester.widget<FunetPremiumMessageBubble>(
            find.byType(FunetPremiumMessageBubble),
          );
          expect(premium.radius, 19);
          expect(premium.horizontalPadding, 14);
          expect(premium.verticalPadding, 9);
          expect(
            premium.isMine,
            side == FunetMessageBubbleSide.right,
          );

          final rect = tester.getRect(_shell);
          final origin = tester.getTopLeft(find.byKey(_boundaryKey));
          final image = await _capture(tester);
          final c = await _pixel(
            tester,
            image,
            (rect.center.dx - origin.dx).toInt(),
            (rect.center.dy - origin.dy).toInt(),
          );
          final base = side == FunetMessageBubbleSide.right
              ? theme.outgoingBubbleColor
              : theme.id == FunetConversationThemeId.funetBlue
                  ? const Color(0xFFE8F1FA)
                  : theme.incomingBubbleColor;
          expect((c.r - base.r).abs(), lessThan(0.08));
          expect((c.g - base.g).abs(), lessThan(0.08));
          expect((c.b - base.b).abs(), lessThan(0.08));
          expect(tester.takeException(), isNull);
        }
      });
    }

    test('FUNET Bleu = défaut', () {
      expect(FunetConversationThemes.defaultTheme.id,
          FunetConversationThemeId.funetBlue);
    });
  });

  group('19-22. responsive / web / overflow', () {
    testWidgets('19. petit écran (320) — largeur max 249.6', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final text = List.filled(30, 'mot').join(' ');
      await tester.pumpWidget(
        _host(_bubble(text), size: const Size(320, 640)),
      );
      expect(_bubbleSize(tester).width, closeTo((320 - 24) * 0.78, 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('20. grand écran (1400) — 78 % de la largeur disponible',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final text = List.filled(60, 'mot').join(' ');
      await tester.pumpWidget(
        _host(_bubble(text), size: const Size(1400, 900)),
      );
      expect(_bubbleSize(tester).width, closeTo((1400 - 24) * 0.78, 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('21-22. tailles web/tablette sans overflow', (tester) async {
      for (final size in const [
        Size(280, 560),
        Size(768, 1024),
        Size(1920, 1080),
      ]) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpWidget(
          _host(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _bubble('Salut 👋'),
                _bubble(
                  List.filled(40, 'texte').join(' '),
                  side: FunetMessageBubbleSide.right,
                ),
              ],
            ),
            size: size,
          ),
        );
        expect(tester.takeException(), isNull);
      }
      addTearDown(() => tester.binding.setSurfaceSize(null));
    });
  });

  group('Intégration FunetFlowBubble — contenu conservé', () {
    FunetChatMessage msg({
      required bool mine,
      String text = 'Coucou',
      FunetMessageStatus status = FunetMessageStatus.sent,
    }) =>
        FunetChatMessage(
          id: 'm-${mine ? 1 : 2}-$text',
          text: text,
          isMine: mine,
          sentAt: DateTime(2026, 10, 2, 14, 32),
          status: status,
        );

    testWidgets('envoyé : bulle droite + heure + statut lu', (tester) async {
      await tester.pumpWidget(
        _host(
          FunetActiveConversationTheme(
            theme: FunetConversationThemes.rose,
            child: FunetFlowBubble(
              message: msg(mine: true, status: FunetMessageStatus.read),
            ),
          ),
        ),
      );
      final bubble =
          tester.widget<FunetMessageBubble>(find.byType(FunetMessageBubble));
      expect(bubble.side, FunetMessageBubbleSide.right);
      expect(bubble.theme.id, FunetConversationThemeId.rose);
      expect(find.text('Coucou'), findsOneWidget);
      expect(find.text('14:32'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (w) => w is FunetIcon && w.symbol == FunetSymbols.checkCircle,
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('reçu : bulle gauche + nom expéditeur', (tester) async {
      await tester.pumpWidget(
        _host(
          FunetActiveConversationTheme(
            theme: FunetConversationThemes.white,
            child: FunetFlowBubble(
              message: msg(mine: false, text: 'Salut toi'),
              senderName: 'Léa',
            ),
          ),
        ),
      );
      final bubble =
          tester.widget<FunetMessageBubble>(find.byType(FunetMessageBubble));
      expect(bubble.side, FunetMessageBubbleSide.left);
      expect(bubble.theme.id, FunetConversationThemeId.white);
      expect(find.text('Salut toi'), findsOneWidget);
      expect(find.text('Léa'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sans thème actif : FUNET Bleu par défaut', (tester) async {
      await tester.pumpWidget(_host(FunetFlowBubble(message: msg(mine: true))));
      final bubble =
          tester.widget<FunetMessageBubble>(find.byType(FunetMessageBubble));
      expect(bubble.theme.id, FunetConversationThemeId.funetBlue);
    });

    testWidgets('suite, lien, réponse, image et audio restent dans la bulle',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        _host(
          Column(
            children: [
              FunetFlowBubble(message: msg(mine: false, text: 'Ok')),
              FunetFlowBubble(message: msg(mine: true, text: 'On se voit')),
              FunetFlowBubble(
                message: msg(
                  mine: false,
                  text: 'Regarde https://funet.app/live 😂',
                ),
              ),
              FunetFlowBubble(
                message: FunetChatMessage(
                  id: 'reply',
                  text: 'D’accord',
                  isMine: true,
                  sentAt: DateTime(2026, 10, 2, 14, 40),
                  replyPreview: 'On se voit',
                  replyAuthor: 'Léa',
                ),
              ),
              FunetFlowBubble(
                message: FunetChatMessage(
                  id: 'photo',
                  text: 'photo du soir',
                  isMine: false,
                  sentAt: DateTime(2026, 10, 2, 14, 41),
                  type: FunetMessageType.image,
                ),
              ),
              FunetFlowBubble(
                message: FunetChatMessage(
                  id: 'clip',
                  text: 'vidéo',
                  isMine: false,
                  sentAt: DateTime(2026, 10, 2, 14, 42),
                  type: FunetMessageType.video,
                ),
              ),
              FunetFlowBubble(
                message: FunetChatMessage(
                  id: 'note',
                  text: 'vocal',
                  isMine: true,
                  sentAt: DateTime(2026, 10, 2, 14, 42),
                  type: FunetMessageType.voice,
                  audioDuration: const Duration(seconds: 4),
                ),
              ),
            ],
          ),
          size: const Size(390, 900),
        ),
      );
      await tester.pump();
      expect(find.text('Ok'), findsOneWidget);
      expect(find.text('On se voit'), findsWidgets);
      expect(find.textContaining('https://funet.app/live'), findsOneWidget);
      expect(find.text('D’accord'), findsOneWidget);
      expect(find.text('photo du soir'), findsOneWidget);
      expect(find.byType(FunetVoicePlayer), findsOneWidget);
      expect(find.text('vidéo'), findsOneWidget);
      expect(find.byType(FunetPremiumMessageBubble), findsNWidgets(7));
      expect(tester.takeException(), isNull);
    });
  });
}
