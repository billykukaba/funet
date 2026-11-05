import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/widgets/funet_reaction_glyph.dart';
import 'package:funet/core/widgets/funet_reaction_icon.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/flow/presentation/widgets/funet_flow_video_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_geometry.dart';

void main() {
  const four = [
    ReactionAction(kind: ReactionKind.like, label: '12'),
    ReactionAction(kind: ReactionKind.comment, label: '3'),
    ReactionAction(kind: ReactionKind.share, label: '1'),
    ReactionAction(kind: ReactionKind.more, label: ''),
  ];

  test('le J’aime reste un cœur, les vues ne deviennent pas trois points', () {
    expect(
      FunetReactionGlyph.glyphKindFor(ReactionKind.like),
      FunetReactionGlyphKind.like,
    );
    expect(
      FunetReactionGlyph.glyphKindFor(ReactionKind.views),
      FunetReactionGlyphKind.views,
    );
  });

  testWidgets('Pour toi — vues encerclées en plus des quatre réactions', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 80,
            height: 640,
            child: _PourToiColumn(),
          ),
        ),
      ),
    );

    final reactions = tester
        .widgetList<FunetHomeReaction>(find.byType(FunetHomeReaction))
        .toList();
    expect(reactions.map((item) => item.kind).toList(), [
      ReactionKind.like,
      ReactionKind.comment,
      ReactionKind.share,
      ReactionKind.more,
      ReactionKind.views,
    ]);
    expect(reactions.every((item) => item.showCircle), isTrue);
    expect(
      tester
          .widgetList<FunetReactionIcon>(find.byType(FunetReactionIcon))
          .where((icon) => icon.type == FunetReactionIconType.views)
          .length,
      1,
    );
    expect(
      tester
          .widgetList<FunetReactionIcon>(find.byType(FunetReactionIcon))
          .where((icon) => icon.type == FunetReactionIconType.like)
          .length,
      1,
    );
  });

  testWidgets('Live — exactement quatre réactions, sans vues', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 80,
            height: 640,
            child: FunetFlowReactionColumn.fromActions(
              four,
              scale: 48,
            ),
          ),
        ),
      ),
    );

    final reactions = tester
        .widgetList<FunetHomeReaction>(find.byType(FunetHomeReaction))
        .toList();
    expect(reactions, hasLength(4));
    expect(
      reactions.any((item) => item.kind == ReactionKind.views),
      isFalse,
    );
    expect(find.byType(FunetReactionIcon), findsWidgets);
    expect(
      tester
          .widgetList<FunetReactionIcon>(find.byType(FunetReactionIcon))
          .where((icon) => icon.type == FunetReactionIconType.views),
      isEmpty,
    );
  });
}

class _PourToiColumn extends StatelessWidget {
  const _PourToiColumn();

  @override
  Widget build(BuildContext context) {
    return FunetFlowReactionColumn.fromActions(
      const [
        ReactionAction(kind: ReactionKind.like, label: '12'),
        ReactionAction(kind: ReactionKind.comment, label: '3'),
        ReactionAction(kind: ReactionKind.share, label: '1'),
        ReactionAction(kind: ReactionKind.more, label: ''),
        ReactionAction(kind: ReactionKind.views, label: '1200'),
      ],
      scale: 48,
    );
  }
}
