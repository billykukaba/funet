import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/widgets/funet_controllable_video.dart';
import 'package:funet/core/widgets/funet_reaction_catalog.dart';
import 'package:funet/core/widgets/funet_video_playback_mode.dart';
import 'package:funet/features/flow/presentation/widgets/flow_clip_view.dart';
import 'package:funet/features/home/presentation/fullscreen/funet_home_fullscreen_page.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_short_live.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_short_live_geometry.dart';

void main() {
  test('géométrie Short Live — 0,55+3,35+0,20+3,35+0,55 = 8', () {
    expect(FunetHomeShortLiveGeometry.validateGeometry(), isTrue);
    expect(FunetHomeShortLiveGeometry.sideInset, 0.55);
    expect(FunetHomeShortLiveGeometry.itemWidth, 3.35);
    expect(FunetHomeShortLiveGeometry.itemHeight, 5.00);
    expect(FunetHomeShortLiveGeometry.itemSpacing, 0.20);
    expect(FunetHomeShortLiveGeometry.twoCardSpan, closeTo(8.0, 1e-9));
    expect(FunetHomeShortLiveGeometry.maxItems, 6);
    expect(FunetHomeShortLiveGeometry.ratio, closeTo(0.67, 0.001));
  });

  test('shortLivesForHome ≤ 6 et liés aux Lives', () {
    final items = FlowMockData.shortLivesForHome();
    expect(items.length, lessThanOrEqualTo(6));
    expect(items.length, 6);
    for (final c in items) {
      expect(c.isShortLive, isTrue);
      expect(c.sourceLiveId, isNotNull);
    }
  });

  testWidgets('Home — 2 cartes entièrement visibles · preview · label',
      (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: TickerMode(
            enabled: false,
            child: FunetHomeShortLiveRow(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('SHORT LIVE'), findsWidgets);
    expect(find.byType(FunetHomeShortLiveCard), findsWidgets);

    final scale = FunetHomeShortLiveGeometry.scaleFor(390);
    final card = tester.getSize(find.byType(FunetHomeShortLiveCard).first);
    expect(
      card.width,
      closeTo(FunetHomeShortLiveGeometry.itemWidth * scale, 0.5),
    );
    expect(
      card.height,
      closeTo(FunetHomeShortLiveGeometry.itemHeight * scale, 0.5),
    );

    // Deux premières cartes entièrement dans le viewport.
    final first = tester.getRect(find.byType(FunetHomeShortLiveCard).at(0));
    final second = tester.getRect(find.byType(FunetHomeShortLiveCard).at(1));
    expect(first.left, greaterThanOrEqualTo(-0.5));
    expect(second.right, lessThanOrEqualTo(390.5));
    expect(
      second.left - first.right,
      closeTo(FunetHomeShortLiveGeometry.itemSpacing * scale, 1.0),
    );

    final videos = tester
        .widgetList<FunetControllableVideo>(find.byType(FunetControllableVideo))
        .toList();
    expect(videos, isNotEmpty);
    expect(
      videos.first.playbackMode,
      FunetVideoPlaybackMode.shortLivePreview,
    );
    expect(
      videos.first.duration,
      FunetHomeShortLiveGeometry.previewDuration,
    );
    // Au plus 2 previews actives.
    final activeCount = videos.where((v) => v.isActive).length;
    expect(activeCount, lessThanOrEqualTo(2));
    expect(activeCount, greaterThanOrEqualTo(1));
  });

  testWidgets('scroll horizontal coexiste avec scroll vertical Home',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: Scaffold(
          body: TickerMode(
            enabled: false,
            child: CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(child: SizedBox(height: 200)),
                const SliverToBoxAdapter(child: FunetHomeShortLiveRow()),
                const SliverToBoxAdapter(
                  child: SizedBox(
                    height: 1600,
                    child: Center(child: Text('BOTTOM_MARKER')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final horizontal = find.descendant(
      of: find.byType(FunetHomeShortLiveRow),
      matching: find.byType(Scrollable),
    );
    await tester.drag(horizontal, const Offset(-120, 0));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('BOTTOM_MARKER'), findsOneWidget);
  });

  testWidgets('tap → plein écran · réactions · retour Home', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: TickerMode(
            enabled: false,
            child: FunetHomeShortLiveRow(),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(FunetHomeShortLiveCard).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(FunetShortLiveFullscreenPage), findsOneWidget);
    expect(find.byType(FunetHomeFullscreenPage), findsOneWidget);
    expect(find.byKey(const Key('short-live-fullscreen-pager')), findsOneWidget);

    final full = tester.widget<FunetControllableVideo>(
      find.descendant(
        of: find.byType(FunetHomeFullscreenPage),
        matching: find.byType(FunetControllableVideo),
      ).first,
    );
    expect(
      full.playbackMode,
      FunetVideoPlaybackMode.fullscreenFullPlayback,
    );
    expect(
      full.duration,
      FunetHomeShortLiveGeometry.fullPlaybackDuration,
    );

    // Réactions plein écran présentes.
    expect(find.text('Like'), findsOneWidget);
    expect(find.text('Commentaire'), findsOneWidget);
    expect(find.text('Partager'), findsOneWidget);
    expect(find.text('Télécharger'), findsOneWidget);
    expect(FunetReactionCatalog.ordered.length, 4);

    await tester.tap(find.byTooltip('Fermer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(FunetShortLiveFullscreenPage), findsNothing);
    expect(find.byType(FunetHomeShortLiveRow), findsOneWidget);
  });

  testWidgets('swipe horizontal plein écran — photo suivante / précédente',
      (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: TickerMode(
            enabled: false,
            child: FunetHomeShortLiveRow(),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byType(FunetHomeShortLiveCard).first);
    await tester.pumpAndSettle();

    expect(find.text('1/6'), findsOneWidget);

    await tester.fling(
      find.byKey(const Key('short-live-fullscreen-pager')),
      const Offset(-400, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('2/6'), findsOneWidget);

    await tester.fling(
      find.byKey(const Key('short-live-fullscreen-pager')),
      const Offset(400, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('1/6'), findsOneWidget);
  });

  testWidgets('responsive Short Live @ 320 / 390 / 800 — pas d’overflow',
      (tester) async {
    for (final width in [320.0, 390.0, 800.0]) {
      tester.view.physicalSize = Size(width, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: const Scaffold(
            body: TickerMode(
              enabled: false,
              child: FunetHomeShortLiveRow(),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(tester.takeException(), isNull);
      expect(find.byType(FunetHomeShortLiveCard), findsWidgets);

      final scale = FunetHomeShortLiveGeometry.scaleFor(width);
      final card = tester.getSize(find.byType(FunetHomeShortLiveCard).first);
      expect(
        card.width,
        closeTo(FunetHomeShortLiveGeometry.itemWidth * scale, 0.5),
      );
      expect(
        card.height,
        closeTo(FunetHomeShortLiveGeometry.itemHeight * scale, 0.5),
      );

      final first = tester.getRect(find.byType(FunetHomeShortLiveCard).at(0));
      final second = tester.getRect(find.byType(FunetHomeShortLiveCard).at(1));
      expect(first.left, greaterThanOrEqualTo(-0.5));
      expect(second.right, lessThanOrEqualTo(width + 0.5));
    }
  });

  testWidgets('Flow Short Live — label SHORT LIVE', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final clip = FlowMockData.shortVideos.firstWhere((c) => c.isShortLive);
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: Scaffold(
          body: TickerMode(
            enabled: false,
            child: FlowShortClipView(clip: clip),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('SHORT LIVE'), findsOneWidget);
    expect(find.byType(FlowShortClipView), findsOneWidget);
  });
}
