import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/icons/funet_reaction_glyph_tokens.dart';
import 'package:funet/core/widgets/funet_reaction_glyph.dart';
import 'package:funet/core/widgets/funet_reaction_system.dart';
import 'package:funet/core/widgets/reaction_rail.dart';

void main() {
  test('catalogue central — ordre et glyphes', () {
    expect(FunetReactionCatalog.ordered.map((s) => s.type).toList(), [
      FunetReactionType.like,
      FunetReactionType.comment,
      FunetReactionType.share,
      FunetReactionType.download,
    ]);
    expect(
      FunetReactionCatalog.glyphKindFor(FunetReactionType.like),
      FunetReactionGlyphKind.like,
    );
    expect(
      FunetReactionCatalog.glyphKindFor(FunetReactionType.comment),
      FunetReactionGlyphKind.comment,
    );
    expect(
      FunetReactionCatalog.glyphKindFor(FunetReactionType.share),
      FunetReactionGlyphKind.share,
    );
    expect(
      FunetReactionCatalog.glyphKindFor(FunetReactionType.download),
      FunetReactionGlyphKind.bookmark,
    );
  });

  test('ReactionAction.resolvedIcon legacy délègue au catalogue', () {
    expect(
      const ReactionAction(kind: ReactionKind.like, label: '1').resolvedIcon,
      Icons.favorite_border_rounded,
    );
    expect(
      const ReactionAction(kind: ReactionKind.comment, label: '1').resolvedIcon,
      Icons.chat_bubble_outline_rounded,
    );
  });

  testWidgets('Home/Flow encerclé · Tendances ouvert — glyphes FUNET',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              FunetCircledReactionRow(
                scale: 100,
                likes: '1',
                comments: '2',
                shares: '3',
                downloads: '4',
              ),
              FunetTendanceReactionRow(
                likes: '1',
                comments: '2',
                shares: '3',
                downloads: '4',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    final buttons = tester.widgetList<FunetReactionButton>(
      find.byType(FunetReactionButton),
    ).toList();
    expect(buttons.length, 8);

    for (var i = 0; i < 4; i++) {
      expect(buttons[i].outlinedCircle, isTrue);
      expect(buttons[i].enclosed, isTrue);
    }
    for (var i = 4; i < 8; i++) {
      expect(buttons[i].outlinedCircle, isFalse);
      expect(buttons[i].enclosed, isFalse);
    }

    expect(find.byType(FunetReactionGlyph), findsNWidgets(8));
    expect(find.byIcon(Icons.favorite_border_rounded), findsNothing);
  });
}
