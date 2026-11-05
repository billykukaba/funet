import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_reaction_glyph.dart';
import 'package:funet/core/widgets/reactions/funet_more_icon.dart';

void main() {
  testWidgets('construction + taille et couleur personnalisées', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: Center(
            child: FunetMoreIcon(
              size: 30,
              color: Colors.orange,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final icon = tester.widget<FunetMoreIcon>(find.byType(FunetMoreIcon));
    expect(icon.size, 30);
    expect(icon.color, Colors.orange);
    expect(tester.getSize(find.byType(FunetMoreIcon)), const Size(30, 30));
  });

  testWidgets('CustomPainter reçoit la couleur', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: FunetMoreIcon(
              size: 24,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(FunetMoreIcon),
        matching: find.byType(CustomPaint),
      ),
    );
    final painter = paint.painter! as FunetMoreIconPainter;
    expect(painter.color, Colors.white);
  });

  testWidgets('façade délègue le more', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: FunetReactionGlyph(
            kind: FunetReactionGlyphKind.more,
            size: 23,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(FunetMoreIcon), findsOneWidget);
    final icon = tester.widget<FunetMoreIcon>(find.byType(FunetMoreIcon));
    expect(icon.size, 23);
    expect(icon.color, FunetColorRoles.reactionIcon);
  });

  testWidgets('aucun cercle DecoratedBox dans FunetMoreIcon', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: FunetMoreIcon(size: 24, color: Colors.white),
          ),
        ),
      ),
    );
    await tester.pump();

    final circles = find.descendant(
      of: find.byType(FunetMoreIcon),
      matching: find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).shape == BoxShape.circle,
      ),
    );
    expect(circles, findsNothing);
  });

  test('shouldRepaint si couleur change', () {
    const a = FunetMoreIconPainter(Colors.white);
    const b = FunetMoreIconPainter(Colors.red);
    expect(a.shouldRepaint(b), isTrue);
  });
}
