import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_announcement.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_announcement_geometry.dart';
import 'package:funet/features/home/presentation/widgets/home_feed_composer.dart';

void main() {
  test('géométrie Annonces Home — 3 × 3,5 · séparation 0,1 · peek 3ᵉ', () {
    expect(FunetHomeAnnouncementGeometry.validateGeometry(), isTrue);
    expect(FunetHomeAnnouncementGeometry.itemWidth, 3.0);
    expect(FunetHomeAnnouncementGeometry.itemHeight, 3.5);
    expect(FunetHomeAnnouncementGeometry.itemSpacing, 0.1);
    expect(FunetHomeAnnouncementGeometry.thirdPeekMeters, greaterThan(0));
  });

  test('homeAnnouncements — plusieurs futures, sans plafond artificiel', () {
    final items = MockData.homeAnnouncements();
    expect(items.length, greaterThanOrEqualTo(3));
    for (final p in items) {
      expect(p.isDiscovert, isTrue);
    }
    final horizons = items.map((p) => p.eventTime).whereType<DateTime>();
    expect(horizons.length, greaterThanOrEqualTo(3));
    final maxDays = horizons
        .map((t) => t.difference(DateTime.now()).inDays)
        .reduce((a, b) => a > b ? a : b);
    expect(maxDays, greaterThan(365 * 3));
  });

  test('fil Home vertical — annonces absentes (carrousel dédié)', () {
    final feed = HomeFeedComposer.compose(MockData.publications);
    for (final e in feed) {
      if (e is HomeFeedPostEntry) {
        expect(e.post.isDiscovert, isFalse);
      }
    }
    expect(HomeFeedRecoKind.events.title, 'Annonces');
  });

  testWidgets('rangée — géométrie · label · 3ᵉ partiellement visible',
      (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const viewport = 390.0;
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: SizedBox(
            width: viewport,
            child: FunetHomeAnnouncementRow(),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('ANNONCE'), findsWidgets);
    expect(find.byType(FunetHomeAnnouncementCard), findsWidgets);

    final scale = FunetHomeAnnouncementGeometry.scaleFor(viewport);
    final card = tester.getSize(find.byType(FunetHomeAnnouncementCard).first);
    expect(card.width, closeTo(3.0 * scale, 0.5));
    expect(card.height, closeTo(3.5 * scale, 0.5));

    expect(find.byType(FunetHomeAnnouncementCard), findsAtLeastNWidgets(2));
    final third = find.byType(FunetHomeAnnouncementCard).at(2);
    final thirdRect = tester.getRect(third);
    expect(thirdRect.left, lessThan(viewport));
    expect(thirdRect.right, greaterThan(viewport));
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
          body: CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 200)),
              const SliverToBoxAdapter(
                child: SizedBox(
                  width: 390,
                  child: FunetHomeAnnouncementRow(),
                ),
              ),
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
    );
    await tester.pump();

    final horizontal = find.descendant(
      of: find.byType(FunetHomeAnnouncementRow),
      matching: find.byType(Scrollable),
    );
    await tester.drag(horizontal, const Offset(-120, 0));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('BOTTOM_MARKER'), findsOneWidget);
  });
}
