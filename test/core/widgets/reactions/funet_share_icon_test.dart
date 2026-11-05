import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/icons/funet_reaction_glyph_tokens.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_reaction_glyph.dart';
import 'package:funet/core/widgets/reactions/funet_share_icon.dart';

void main() {
  testWidgets('construction + taille et couleur personnalisées', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: Center(
            child: FunetShareIcon(
              size: 30,
              color: Colors.orange,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final icon = tester.widget<FunetShareIcon>(find.byType(FunetShareIcon));
    expect(icon.size, 30);
    expect(icon.color, Colors.orange);
    expect(tester.getSize(find.byType(FunetShareIcon)), const Size(30, 30));
  });

  testWidgets('CustomPainter reçoit couleur et stroke', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: FunetShareIcon(
              size: 24,
              color: Colors.white,
              strokeWidth: 2.0,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(FunetShareIcon),
        matching: find.byType(CustomPaint),
      ),
    );
    final painter = paint.painter! as FunetShareIconPainter;
    expect(painter.color, Colors.white);
    expect(painter.strokeWidth, 2.0);
  });

  testWidgets('façade délègue le share', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: FunetReactionGlyph(
            kind: FunetReactionGlyphKind.share,
            size: 23,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(FunetShareIcon), findsOneWidget);
    final icon = tester.widget<FunetShareIcon>(find.byType(FunetShareIcon));
    expect(icon.size, 23);
    expect(icon.color, FunetColorRoles.reactionIcon);
  });

  testWidgets('aucun cercle DecoratedBox dans FunetShareIcon', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: FunetShareIcon(size: 24, color: Colors.white),
          ),
        ),
      ),
    );
    await tester.pump();

    final circles = find.descendant(
      of: find.byType(FunetShareIcon),
      matching: find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).shape == BoxShape.circle,
      ),
    );
    expect(circles, findsNothing);
  });

  test('shouldRepaint si couleur change', () {
    const a = FunetShareIconPainter(color: Colors.white, strokeWidth: 1.8);
    const b = FunetShareIconPainter(color: Colors.red, strokeWidth: 1.8);
    expect(a.shouldRepaint(b), isTrue);
  });
}
