import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/theme/funet_breakpoints.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_shadows.dart';
import 'package:funet/core/theme/funet_spacing.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_button.dart';
import 'package:funet/core/widgets/funet_selected_icon_ring.dart';
import 'package:funet/core/widgets/funet_skeleton.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_logo.dart';

void main() {
  test('Design System spacing grid is coherent', () {
    expect(FunetSpacing.xs, 4);
    expect(FunetSpacing.s, 8);
    expect(FunetSpacing.m, 12);
    expect(FunetSpacing.l, 16);
    expect(FunetSpacing.xl20, 20);
    expect(FunetSpacing.xl, 24);
    expect(FunetSpacing.xxl, 32);
    expect(FunetSpacing.xxxl, 40);
    expect(FunetSpacing.huge, 48);
  });

  test('Semantic colors keep brand blue rare', () {
    expect(FunetColors.funetBlue, const Color(0xFF00A3FF));
    expect(FunetColorRoles.primaryAction, FunetColors.funetBlue);
    expect(FunetColorRoles.likeActive, FunetColors.likeRed);
    expect(FunetColorRoles.favoriteState, FunetColors.favoriteGold);
  });

  test('Radius aliases exist', () {
    expect(FunetRadius.radiusSmall, FunetRadius.xs);
    expect(FunetRadius.radiusPill, FunetRadius.capsule);
  });

  test('Shadows navGlow is empty (no aggressive halo)', () {
    expect(FunetShadows.navGlow, isEmpty);
  });

  test('Breakpoints feed max width', () {
    expect(FunetBreakpoints.feedMaxWidth, 680);
    expect(FunetBreakpoints.tablet, 600);
    expect(FunetBreakpoints.desktop, 900);
  });

  test('Typography hierarchy sizes', () {
    expect(FunetTypography.displayLarge().fontSize, 32);
    expect(FunetTypography.bodyMedium().fontSize, 15);
    expect(FunetTypography.labelSmall().fontSize, 11);
  });

  test('Motion tokens', () {
    expect(FunetMotion.instant.inMilliseconds, 100);
    expect(FunetMotion.fast.inMilliseconds, 120);
    expect(FunetMotion.panel.inMilliseconds, 300);
  });

  testWidgets('FunetHomeLogo renders funet without animation controller',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.darkTheme,
        home: const Scaffold(body: Center(child: FunetHomeLogo())),
      ),
    );
    expect(find.text('funet'), findsOneWidget);
  });

  testWidgets('FunetSelectedIconRing remains discrete', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FunetSelectedIconRing(child: Icon(Icons.home)),
        ),
      ),
    );
    final box =
        tester.widget<AnimatedContainer>(find.byType(AnimatedContainer));
    final deco = box.decoration! as BoxDecoration;
    expect(deco.boxShadow, isNull);
  });

  testWidgets('FunetButton ghost variant builds', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.darkTheme,
        home: Scaffold(
          body: FunetButton(
            label: 'Ghost',
            variant: FunetButtonVariant.ghost,
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(find.text('Ghost'), findsOneWidget);
  });

  testWidgets('FunetSkeleton builds', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: FunetSkeleton(width: 100, height: 12)),
      ),
    );
    expect(find.byType(FunetSkeleton), findsOneWidget);
  });
}
