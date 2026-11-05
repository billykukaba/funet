import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/icons/funet_icon_geometry.dart';
import 'package:funet/core/icons/funet_icon_system.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/funet_chat_icon.dart';
import 'package:funet/core/widgets/funet_navigation_item_visual.dart';

void main() {
  test('tokens conteneur et stroke', () {
    expect(FunetIconTokens.navIconBox, 28);
    final stroke = FunetIconGeometry.strokeFor(28);
    expect(stroke, closeTo(28 * 0.076, 0.01));
    expect(stroke, inInclusiveRange(1.6, 2.4));
  });

  test('couleurs active / inactive = tokens', () {
    expect(FunetIconTokens.iconActiveColor, FunetColors.primary);
    expect(
      FunetIconTokens.iconInactiveColor,
      FunetColorRoles.inactiveIconColor,
    );
  });

  testWidgets('cinq glyphes nav — même box, pas d’overflow', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              for (final kind in FunetNavIconKind.values)
                FunetNavIcon(kind: kind, active: kind == FunetNavIconKind.home),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(FunetNavIcon), findsNWidgets(5));
    for (final kind in FunetNavIconKind.values) {
      final icon = find.byWidgetPredicate(
        (w) => w is FunetNavIcon && w.kind == kind,
      );
      expect(tester.getSize(icon), const Size(28, 28));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('active / inactive — même taille de conteneur', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              FunetNavIcon(kind: FunetNavIconKind.chat, active: false),
              FunetNavIcon(kind: FunetNavIconKind.chat, active: true),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    final sizes = tester
        .widgetList<FunetNavIcon>(find.byType(FunetNavIcon))
        .map((w) => w.size)
        .toSet();
    expect(sizes, {FunetIconTokens.navIconBox});
  });

  test('active scale ≤ 1.02', () {
    expect(FunetIconTokens.iconActiveScale, lessThanOrEqualTo(1.02));
  });

  testWidgets('nav visual — pas de barre sous l’icône active', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FunetNavigationItemVisual(
            active: true,
            label: 'Accueil',
            icon: FunetNavIcon(kind: FunetNavIconKind.home, active: true),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(FunetNavigationItemVisual), findsOneWidget);
    expect(find.byType(AnimatedOpacity), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('actif / inactif — même taille de rendu (28)', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              FunetNavIcon(kind: FunetNavIconKind.home, active: false),
              FunetNavIcon(kind: FunetNavIconKind.home, active: true),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    final rects = find.byType(FunetNavIcon).evaluate().map((e) {
      return tester.getSize(find.byWidget(e.widget));
    }).toList();
    expect(rects[0], const Size(28, 28));
    expect(rects[1], const Size(28, 28));
  });

  testWidgets('Chat — nouveau glyphe bulle + 3 points, box 28', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              FunetNavIcon(kind: FunetNavIconKind.chat, active: false),
              FunetNavIcon(kind: FunetNavIconKind.chat, active: true),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(FunetChatIcon), findsNWidgets(2));
    for (final icon in tester.widgetList<FunetChatIcon>(find.byType(FunetChatIcon))) {
      expect(icon.size, FunetIconTokens.navIconBox);
    }
    expect(tester.takeException(), isNull);
  });
}

