import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_geometry.dart';

/// Vérifie que les centres des cercles partagent la même ordonnée Y.
void main() {
  Future<void> pumpRow(
    WidgetTester tester, {
    required List<ReactionAction> actions,
    double width = 390,
  }) async {
    tester.view.physicalSize = Size(width, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final scale = FunetHomeGeometry.scaleFor(width);
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: Scaffold(
          backgroundColor: Colors.black,
          body: Align(
            alignment: Alignment.topLeft,
            child: FunetHomeReactionRow.fromActions(
              actions,
              scale: scale,
              // Home Phase B2 : sans cercles décoratifs.
              showCircle: false,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  List<ReactionAction> sample({
    String like = '22000',
    String comment = '1000',
    String share = '488',
    String download = '',
  }) =>
      [
        ReactionAction(
          kind: ReactionKind.like,
          label: like,
          onTap: () {},
        ),
        ReactionAction(
          kind: ReactionKind.comment,
          label: comment,
          onTap: () {},
        ),
        ReactionAction(
          kind: ReactionKind.share,
          label: share,
          onTap: () {},
        ),
        ReactionAction(
          kind: ReactionKind.download,
          label: download,
          onTap: () {},
        ),
        ReactionAction(
          kind: ReactionKind.more,
          label: 'More',
          onTap: () {},
        ),
      ];

  List<Offset> circleCenters(WidgetTester tester) {
    final circles = find.byWidgetPredicate(
      (w) =>
          w is SizedBox &&
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('funet-reaction-circle-'),
    );
    expect(circles, findsNWidgets(5));
    final centers = <Offset>[];
    for (final el in circles.evaluate()) {
      final box = el.renderObject! as RenderBox;
      final topLeft = box.localToGlobal(Offset.zero);
      centers.add(
        Offset(
          topLeft.dx + box.size.width / 2,
          topLeft.dy + box.size.height / 2,
        ),
      );
    }
    // Tri gauche → droite pour vérifier l’ordre.
    centers.sort((a, b) => a.dx.compareTo(b.dx));
    return centers;
  }

  testWidgets('5 cercles — même Y, ordre like→comment→share→download→more',
      (tester) async {
    await pumpRow(tester, actions: sample());

    final reactions = tester
        .widgetList<FunetHomeReaction>(find.byType(FunetHomeReaction))
        .toList();
    expect(reactions.length, 5);

    final centers = circleCenters(tester);
    final y0 = centers.first.dy;
    for (final c in centers) {
      expect(c.dy, closeTo(y0, 0.5), reason: 'cercles non coplanaires');
    }

    for (var i = 1; i < centers.length; i++) {
      expect(centers[i].dx, greaterThan(centers[i - 1].dx));
    }

    expect(tester.takeException(), isNull);
  });

  testWidgets('compteur long / absent — cercles restent coplanaires',
      (tester) async {
    await pumpRow(
      tester,
      actions: sample(like: '1200000', comment: '', share: '4K', download: ''),
    );

    final centers = circleCenters(tester);
    final y0 = centers.first.dy;
    for (final c in centers) {
      expect(c.dy, closeTo(y0, 0.5));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('hauteurs d’items identiques (slot compteur stable)',
      (tester) async {
    await pumpRow(
      tester,
      actions: sample(like: '22K', comment: '', share: '1', download: ''),
    );
    final boxes = find
        .byType(FunetHomeReaction)
        .evaluate()
        .map((e) => e.renderObject! as RenderBox)
        .toList();
    expect(boxes.length, 5);
    final h0 = boxes.first.size.height;
    for (final b in boxes) {
      expect(b.size.height, closeTo(h0, 0.5));
    }
  });

  for (final width in [320.0, 390.0, 428.0]) {
    testWidgets('responsive rangée @ ${width.toInt()} px — pas d’overflow',
        (tester) async {
      await pumpRow(tester, actions: sample(), width: width);
      expect(find.byType(FunetHomeReactionRow), findsOneWidget);
      expect(find.byType(FunetHomeReaction), findsNWidgets(5));
      final centers = circleCenters(tester);
      final y0 = centers.first.dy;
      for (final c in centers) {
        expect(c.dy, closeTo(y0, 0.5));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('icônes FUNET conservées (pas Facebook)', (tester) async {
    await pumpRow(tester, actions: sample());
    expect(find.byIcon(Icons.thumb_up), findsNothing);
    expect(find.byType(FunetHomeReaction), findsNWidgets(5));
    expect(
      tester
          .widgetList<FunetHomeReaction>(find.byType(FunetHomeReaction))
          .last
          .icon,
      FunetSymbols.moreHoriz,
    );
  });

  testWidgets('rangée alignée à gauche (pas centrée écran)', (tester) async {
    await pumpRow(tester, actions: sample(), width: 390);
    final row = tester.getRect(find.byType(FunetHomeReactionRow));
    // Inset gauche 0.35 m × scale(390) ≈ 17 px — pas au centre.
    expect(row.left, lessThan(40));
    expect(row.center.dx, lessThan(195));
  });
}
