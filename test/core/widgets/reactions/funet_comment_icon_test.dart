import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/icons/funet_reaction_glyph_tokens.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_reaction_glyph.dart';
import 'package:funet/core/widgets/reactions/funet_comment_icon.dart';

void main() {
  testWidgets('construction + taille et couleur personnalisées', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: Center(
            child: FunetCommentIcon(
              size: 28,
              color: Colors.cyan,
              isActive: false,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final icon = tester.widget<FunetCommentIcon>(find.byType(FunetCommentIcon));
    expect(icon.size, 28);
    expect(icon.color, Colors.cyan);
    expect(icon.isActive, isFalse);

    final box = tester.getSize(find.byType(FunetCommentIcon));
    expect(box, const Size(28, 28));
  });

  testWidgets('état normal — outline (pas de fill)', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: FunetCommentIcon(
              isActive: false,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(FunetCommentIcon),
        matching: find.byType(CustomPaint),
      ),
    );
    final painter = paint.painter! as FunetCommentIconPainter;
    expect(painter.isActive, isFalse);
    expect(painter.color, Colors.white);
  });

  testWidgets('état actif — fill si demandé par la façade', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: FunetCommentIcon(
              isActive: true,
              color: Colors.white,
              activeColor: Colors.amber,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(FunetCommentIcon),
        matching: find.byType(CustomPaint),
      ),
    );
    final painter = paint.painter! as FunetCommentIconPainter;
    expect(painter.isActive, isTrue);
    expect(painter.color, Colors.amber);
  });

  testWidgets('façade délègue le comment — défaut inactif', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: FunetReactionGlyph(
            kind: FunetReactionGlyphKind.comment,
            size: 23,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(FunetCommentIcon), findsOneWidget);
    final icon = tester.widget<FunetCommentIcon>(find.byType(FunetCommentIcon));
    expect(icon.isActive, isFalse);
    expect(icon.size, 23);
    expect(icon.color, FunetColorRoles.reactionIcon);
  });

  testWidgets('aucun DecoratedBox cercle dans FunetCommentIcon', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: FunetCommentIcon(size: 24, color: Colors.white),
          ),
        ),
      ),
    );
    await tester.pump();

    final circles = find.descendant(
      of: find.byType(FunetCommentIcon),
      matching: find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            (w.decoration! as BoxDecoration).shape == BoxShape.circle,
      ),
    );
    expect(circles, findsNothing);
  });
}
