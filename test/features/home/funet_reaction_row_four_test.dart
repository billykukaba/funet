import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/widgets/funet_reaction_glyph.dart';
import 'package:funet/core/widgets/funet_reaction_system.dart';
import 'package:funet/core/widgets/funet_reaction_icon.dart';
import 'package:funet/core/widgets/like_reaction_button.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_video_geometry.dart';
import 'package:funet/features/home/presentation/widgets/home_reaction_cluster.dart';

void main() {
  final taps = <String>[];

  List<ReactionAction> sample() {
    return [
      const ReactionAction(kind: ReactionKind.download, label: ''),
      const ReactionAction(kind: ReactionKind.favorite, label: '9'),
      ReactionAction(
        kind: ReactionKind.more,
        label: 'More',
        onTap: () => taps.add('more'),
      ),
      ReactionAction(
        kind: ReactionKind.share,
        label: '2100',
        onTap: () => taps.add('share'),
      ),
      ReactionAction(
        kind: ReactionKind.comment,
        label: '744',
        onTap: () => taps.add('comment'),
      ),
      const ReactionAction(kind: ReactionKind.like, label: '12000'),
    ];
  }

  test('ordre visible — quatre actions, sans signet', () {
    final ordered = FunetReactionOrder.apply(sample());
    expect(ordered.map((action) => action.kind).toList(), [
      ReactionKind.like,
      ReactionKind.comment,
      ReactionKind.share,
      ReactionKind.more,
    ]);
    expect(
      ordered.any(
        (action) =>
            action.kind == ReactionKind.download ||
            action.kind == ReactionKind.favorite,
      ),
      isFalse,
    );
  });

  testWidgets('photo — quatre boutons, cœur, compteurs, largeurs', (
    tester,
  ) async {
    taps.clear();
    Future<void> pump(double width) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: Scaffold(
            body: SizedBox(
              width: width,
              child: FunetSinglePhotoGeometry(
                type: FunetPhotoDescriptionType.short,
                photo: const ColoredBox(color: Colors.black),
                reactions: sample(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    await pump(390);
    final reactions = tester
        .widgetList<FunetHomeReaction>(find.byType(FunetHomeReaction))
        .toList();
    expect(reactions, hasLength(4));
    expect(reactions.map((item) => item.kind).toList(), [
      ReactionKind.like,
      ReactionKind.comment,
      ReactionKind.share,
      ReactionKind.more,
    ]);
    expect(reactions[0].count, '12 K');
    expect(reactions[1].count, '744');
    expect(reactions[2].count, '2,1 K');
    expect(reactions[3].count, isNull);
    expect(_likeGlyph(tester).active, isFalse);
    expect(_bookmarkIcons(tester), 0);

    await tester
        .tap(find.byKey(const ValueKey('funet-reaction-circle-J’aime')));
    await tester.pump();
    expect(_likeGlyph(tester).active, isTrue);

    await tester
        .tap(find.byKey(const ValueKey('funet-reaction-circle-Commentaires')));
    await tester.pump();
    await tester
        .tap(find.byKey(const ValueKey('funet-reaction-circle-Partager')));
    await tester.pump();
    await tester.tap(
        find.byKey(const ValueKey('funet-reaction-circle-Plus d’options')));
    await tester.pump();
    expect(taps, ['comment', 'share', 'more']);

    await pump(320);
    expect(find.byType(FunetHomeReaction), findsNWidgets(4));
    await pump(800);
    expect(find.byType(FunetHomeReaction), findsNWidgets(4));
    expect(tester.takeException(), isNull);
  });

  testWidgets('vidéo — quatre boutons dans l’ordre, sans signet', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: Scaffold(
          body: SizedBox(
            width: 390,
            child: FunetHomeVideoPublication(
              reactions: sample(),
              video: const ColoredBox(color: Colors.black),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final keys = [
      'home-video-action-like',
      'home-video-action-comment',
      'home-video-action-share',
      'home-video-action-more',
    ];
    expect(
        find.byKey(const ValueKey('home-video-action-download')), findsNothing);
    var previousTop = -1.0;
    for (final key in keys) {
      final rect = tester.getRect(find.byKey(ValueKey(key)));
      expect(rect.top, greaterThan(previousTop));
      expect(rect.width, greaterThanOrEqualTo(48));
      previousTop = rect.top;
    }
    expect(find.text('12 K'), findsOneWidget);
    expect(find.text('744'), findsOneWidget);
    expect(find.text('2,1 K'), findsOneWidget);
    expect(find.byType(LikeReactionButton), findsOneWidget);
    expect(_likeGlyph(tester).kind, FunetReactionGlyphKind.like);
    expect(_likeGlyph(tester).active, isFalse);
    await tester.tap(find.byType(LikeReactionButton));
    await tester.pump();
    expect(_likeGlyph(tester).active, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rangée partagée — Futexte et fils, quatre boutons alignés', (
    tester,
  ) async {
    taps.clear();
    Future<void> pump(double width) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: Scaffold(
            body: SizedBox(
              width: width,
              child: HomeReactionCluster(
                actions: sample(),
                axis: Axis.horizontal,
                buttonSize: 44,
                spacing: 12,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    await pump(390);
    final keys = [
      'funet-row-action-like',
      'funet-row-action-comment',
      'funet-row-action-share',
      'funet-row-action-more',
    ];
    expect(
        find.byKey(const ValueKey('funet-row-action-download')), findsNothing);
    expect(
        find.byKey(const ValueKey('funet-row-action-favorite')), findsNothing);
    Rect? previous;
    for (final key in keys) {
      final rect = tester.getRect(find.byKey(ValueKey(key)));
      expect(rect.width, greaterThanOrEqualTo(44));
      expect(rect.height, greaterThanOrEqualTo(44));
      if (previous != null) {
        expect(rect.left, greaterThan(previous.right - 1));
        expect(rect.top, closeTo(previous.top, 1));
      }
      previous = rect;
    }
    expect(find.text('12000'), findsOneWidget);
    expect(find.text('744'), findsOneWidget);
    expect(find.text('2100'), findsOneWidget);
    expect(find.text('More'), findsNothing);
    expect(_bookmarkIcons(tester), 0);
    expect(find.byType(LikeReactionButton), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('funet-row-action-comment')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('funet-row-action-share')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('funet-row-action-more')));
    await tester.pump();
    expect(taps, ['comment', 'share', 'more']);

    await pump(320);
    expect(find.byKey(const ValueKey('funet-row-action-more')), findsOneWidget);
    final first =
        tester.getRect(find.byKey(const ValueKey('funet-row-action-like')));
    final last =
        tester.getRect(find.byKey(const ValueKey('funet-row-action-more')));
    expect(last.top, closeTo(first.top, 1));
    expect(last.right, lessThanOrEqualTo(320));

    await pump(840);
    expect(find.byType(HomeReactionCluster), findsOneWidget);
    expect(find.byKey(const ValueKey('funet-row-action-like')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

FunetReactionGlyph _likeGlyph(WidgetTester tester) {
  return tester
      .widgetList<FunetReactionGlyph>(find.byType(FunetReactionGlyph))
      .firstWhere((glyph) => glyph.kind == FunetReactionGlyphKind.like);
}

int _bookmarkIcons(WidgetTester tester) {
  return tester
      .widgetList<FunetReactionIcon>(find.byType(FunetReactionIcon))
      .where((icon) => icon.type == FunetReactionIconType.bookmark)
      .length;
}
