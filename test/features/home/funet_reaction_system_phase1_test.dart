import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_ai_preview_chip.dart';
import 'package:funet/core/widgets/funet_reaction_system.dart';
import 'package:funet/core/widgets/funet_trend_reaction_bar.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_publication_card.dart';

void main() {
  test('ordre officiel Like · Comment · Share · Download', () {
    expect(
      FunetReactionOrder.standard,
      [
        FunetReactionType.like,
        FunetReactionType.comment,
        FunetReactionType.share,
        FunetReactionType.download,
      ],
    );

    final ordered = FunetReactionOrder.apply(const [
      ReactionAction(kind: ReactionKind.share, label: '1'),
      ReactionAction(kind: ReactionKind.download, label: '2'),
      ReactionAction(kind: ReactionKind.like, label: '3'),
      ReactionAction(kind: ReactionKind.comment, label: '4'),
      ReactionAction(kind: ReactionKind.more, label: ''),
    ]);

    expect(ordered.map((a) => a.kind).toList(), [
      ReactionKind.like,
      ReactionKind.comment,
      ReactionKind.share,
      ReactionKind.download,
      ReactionKind.more,
    ]);
  });

  testWidgets('Tendances — Aperçu IA + espace + réactions non encerclées',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final topic = TendanceMockData.topics.first;
    final pubs = TendanceMockData.publicationsFor(topic.id);
    expect(pubs, isNotEmpty);

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: Scaffold(
          body: SingleChildScrollView(
            child: TendancePublicationCard(
              publication: pubs.first,
              topicRank: 1,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(FunetAiPreviewChip), findsOneWidget);
    expect(find.byType(FunetTrendReactionBar), findsOneWidget);
    expect(find.byType(FunetTendanceReactionRow), findsOneWidget);

    final chip = tester.getRect(find.byType(FunetAiPreviewChip));
    final firstBtn = tester.getRect(find.byType(FunetReactionButton).first);
    expect(firstBtn.left, greaterThan(chip.right + 20));
    expect(firstBtn.top, closeTo(chip.top, 24));

    // Pas de cercle Container autour des icônes Tendances.
    final buttons = find.descendant(
      of: find.byType(FunetTendanceReactionRow),
      matching: find.byType(FunetReactionButton),
    );
    expect(buttons, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      final btn = tester.widget<FunetReactionButton>(buttons.at(i));
      expect(btn.outlinedCircle, isFalse);
      expect(btn.iconSize, FunetIconSizes.normal);
    }

    expect(
      tester.widget<FunetReactionButton>(buttons.at(0)).type,
      FunetReactionType.like,
    );
    expect(
      tester.widget<FunetReactionButton>(buttons.at(1)).type,
      FunetReactionType.comment,
    );
    expect(
      tester.widget<FunetReactionButton>(buttons.at(2)).type,
      FunetReactionType.share,
    );
    expect(
      tester.widget<FunetReactionButton>(buttons.at(3)).type,
      FunetReactionType.download,
    );
  });

  testWidgets('Home / Flow — boutons encerclés ordre officiel', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: Center(
            child: FunetCircledReactionRow(
              scale: 48.75,
              likes: '1',
              comments: '2',
              shares: '3',
              downloads: '4',
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final buttons = find.byType(FunetReactionButton);
    expect(buttons, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      expect(
        tester.widget<FunetReactionButton>(buttons.at(i)).outlinedCircle,
        isTrue,
      );
    }
    expect(
      tester.widget<FunetReactionButton>(buttons.at(0)).type,
      FunetReactionType.like,
    );
    expect(
      tester.widget<FunetReactionButton>(buttons.at(3)).type,
      FunetReactionType.download,
    );
  });
}
