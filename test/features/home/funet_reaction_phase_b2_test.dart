import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_publication_reaction_rail.dart';
import 'package:funet/core/widgets/funet_reaction_glyph.dart';
import 'package:funet/core/widgets/like_reaction_button.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_geometry.dart';

void main() {
  group('Phase B2 — Like premium', () {
    testWidgets('like actif devient rouge et reste rouge', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: Scaffold(
            body: Center(
              child: LikeReactionButton(
                size: 48,
                compact: true,
                onLiked: () => taps++,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(LikeReactionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(taps, 1);
      final glyph = tester.widget<FunetReactionGlyph>(
        find.byType(FunetReactionGlyph),
      );
      expect(glyph.active, isTrue);
      expect(glyph.color, FunetColorRoles.likeActive);
    });

    testWidgets('unlike restaure l’apparence inactive — un seul callback',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: Scaffold(
            body: Center(
              child: LikeReactionButton(
                size: 48,
                compact: true,
                onLiked: () => taps++,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(LikeReactionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byType(LikeReactionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      expect(taps, 2);
      final glyph = tester.widget<FunetReactionGlyph>(
        find.byType(FunetReactionGlyph),
      );
      expect(glyph.active, isFalse);
      expect(glyph.color, FunetColorRoles.reactionIcon);
    });

    testWidgets('animation ne remplace pas l’état métier contrôlé',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: const Scaffold(
            body: Center(
              child: LikeReactionButton(
                size: 48,
                compact: true,
                liked: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(
        tester.widget<FunetReactionGlyph>(find.byType(FunetReactionGlyph)).active,
        isFalse,
      );
    });
  });

  group('Phase B2 — cercles Home vs Flow', () {
    List<ReactionAction> sample() => [
          ReactionAction(kind: ReactionKind.like, label: '12', onTap: () {}),
          ReactionAction(kind: ReactionKind.comment, label: '3', onTap: () {}),
          ReactionAction(kind: ReactionKind.share, label: '1', onTap: () {}),
        ];

    testWidgets('Home rail — showCircle false (pas de BoxDecoration cercle)',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: Scaffold(
            body: FunetPublicationReactionRail.fromActions(
              sample(),
              showCircle: false,
            ),
          ),
        ),
      );
      await tester.pump();

      final rail = tester.widget<FunetPublicationReactionRail>(
        find.byType(FunetPublicationReactionRail),
      );
      expect(rail.showCircle, isFalse);

      // Pas d’Ink décoré en cercle sur les items non-like/favorite.
      final inks = find.byWidgetPredicate(
        (w) =>
            w is Ink &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).shape == BoxShape.circle,
      );
      expect(inks, findsNothing);
    });

    testWidgets('Flow / défaut — showCircle true conserve les cercles',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: Scaffold(
            body: FunetPublicationReactionRail.fromActions(sample()),
          ),
        ),
      );
      await tester.pump();

      final rail = tester.widget<FunetPublicationReactionRail>(
        find.byType(FunetPublicationReactionRail),
      );
      expect(rail.showCircle, isTrue);

      final inks = find.byWidgetPredicate(
        (w) =>
            w is Ink &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).shape == BoxShape.circle,
      );
      // comment + share (like utilise LikeReactionButton sans Ink cercle dédié
      // quand kind==like — le cercle parent Ink enveloppe).
      expect(inks, findsWidgets);
    });

    testWidgets('FunetHomeReaction showCircle false — pas de DecoratedBox cercle',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: Scaffold(
            body: FunetHomeReactionRow.fromActions(
              sample(),
              scale: 48.75,
              showCircle: false,
            ),
          ),
        ),
      );
      await tester.pump();

      final reactions = tester
          .widgetList<FunetHomeReaction>(find.byType(FunetHomeReaction))
          .toList();
      expect(reactions.every((r) => r.showCircle == false), isTrue);

      final circles = find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).shape == BoxShape.circle,
      );
      expect(circles, findsNothing);
    });

    testWidgets('FunetHomeReaction défaut — cercles présents (Flow)',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: Scaffold(
            body: FunetHomeReactionRow.fromActions(
              sample(),
              scale: 48.75,
            ),
          ),
        ),
      );
      await tester.pump();

      final reactions = tester
          .widgetList<FunetHomeReaction>(find.byType(FunetHomeReaction))
          .toList();
      expect(reactions.every((r) => r.showCircle == true), isTrue);

      final circles = find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).shape == BoxShape.circle,
      );
      expect(circles, findsNWidgets(3));
    });
  });

  group('Phase B2 — disposition Home', () {
    testWidgets('rangée horizontale alignée à gauche', (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: FunetHomeReactionRow.fromActions(
                [
                  ReactionAction(
                    kind: ReactionKind.like,
                    label: '22K',
                    onTap: () {},
                  ),
                  ReactionAction(
                    kind: ReactionKind.comment,
                    label: '1K',
                    onTap: () {},
                  ),
                ],
                scale: FunetHomeGeometry.scaleFor(390),
                showCircle: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final row = tester.getRect(find.byType(FunetHomeReactionRow));
      expect(row.left, lessThan(40));
      expect(row.center.dx, lessThan(195));
    });

    testWidgets('colonne verticale reste dans la hauteur média', (tester) async {
      const heightMeters = 4.0;
      final scale = FunetHomeGeometry.scaleFor(390);

      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: Scaffold(
            body: SizedBox(
              height: heightMeters * scale,
              child: FunetHomeReactionColumn.fromActions(
                [
                  ReactionAction(
                    kind: ReactionKind.like,
                    label: '1',
                    onTap: () {},
                  ),
                  ReactionAction(
                    kind: ReactionKind.comment,
                    label: '2',
                    onTap: () {},
                  ),
                ],
                scale: scale,
                publicationHeightMeters: heightMeters,
                showCircle: false,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final col = tester.getRect(find.byType(FunetHomeReactionColumn));
      final mediaBottom = heightMeters * scale;
      expect(col.bottom, lessThanOrEqualTo(mediaBottom + 0.5));
      expect(col.top, greaterThanOrEqualTo(-0.5));
    });
  });
}
