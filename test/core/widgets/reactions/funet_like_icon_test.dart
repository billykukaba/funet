import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/icons/funet_reaction_glyph_tokens.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_reaction_glyph.dart';
import 'package:funet/core/widgets/reactions/funet_like_icon.dart';

void main() {
  testWidgets('état inactif — contour, pas de fill forcé', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: Center(
            child: FunetLikeIcon(
              isActive: false,
              size: 24,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final icon = tester.widget<FunetLikeIcon>(find.byType(FunetLikeIcon));
    expect(icon.isActive, isFalse);
    expect(icon.color, Colors.white);

    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(FunetLikeIcon),
        matching: find.byType(CustomPaint),
      ),
    );
    final painter = paint.painter! as FunetLikeIconPainter;
    expect(painter.isActive, isFalse);
    expect(painter.color, Colors.white);
  });

  testWidgets('état actif — fill + activeColor', (tester) async {
    const active = Color(0xFFFF3B5C);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: FunetLikeIcon(
              isActive: true,
              size: 24,
              activeColor: active,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final paint = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(FunetLikeIcon),
        matching: find.byType(CustomPaint),
      ),
    );
    final painter = paint.painter! as FunetLikeIconPainter;
    expect(painter.isActive, isTrue);
    expect(painter.color, active);
  });

  testWidgets('façade FunetReactionGlyph délègue le like', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: FunetReactionGlyph(
            kind: FunetReactionGlyphKind.like,
            size: 23,
            active: true,
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(FunetLikeIcon), findsOneWidget);
    final icon = tester.widget<FunetLikeIcon>(find.byType(FunetLikeIcon));
    expect(icon.isActive, isTrue);
    expect(icon.size, 23);
    expect(icon.activeColor, FunetColorRoles.likeActive);
  });

  test('shouldRepaint si isActive change', () {
    const a = FunetLikeIconPainter(
      color: Colors.white,
      strokeWidth: 1.8,
      isActive: false,
    );
    const b = FunetLikeIconPainter(
      color: Colors.white,
      strokeWidth: 1.8,
      isActive: true,
    );
    expect(a.shouldRepaint(b), isTrue);
  });
}
