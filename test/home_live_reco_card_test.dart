import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/features/home/presentation/widgets/home_explore_layout.dart';
import 'package:funet/features/home/presentation/widgets/home_feed_composer.dart';
import 'package:funet/features/home/presentation/widgets/home_feed_recommendation_block.dart';
import 'package:funet/features/home/presentation/widgets/home_live_reco_card.dart';
import 'package:funet/features/home/presentation/widgets/home_short_live_card.dart';
import 'package:funet/features/home/presentation/widgets/recommended_live_card.dart';

void main() {
  testWidgets('Short Lives : cartes immersives signature Home', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: HomeFeedRecommendationBlock(
              kind: HomeFeedRecoKind.shortLives,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.byType(HomeShortLiveCard), findsWidgets);
    expect(find.text('SHORT LIVE'), findsWidgets);

    final card = tester.getSize(find.byType(HomeShortLiveCard).first);
    expect(card.height, greaterThanOrEqualTo(300));
    expect(card.width, greaterThanOrEqualTo(200));
  });

  testWidgets('Lives recommandés : format paysage distinct (Module 3)', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: HomeFeedRecommendationBlock(
              kind: HomeFeedRecoKind.lives,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.byType(RecommendedLiveCard), findsWidgets);
    expect(find.text('LIVE'), findsWidgets);
  });

  testWidgets('responsive dims Short Lives phone / desktop', (tester) async {
    for (final w in <double>[390, 768, 1200]) {
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: Size(w, 800)),
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  final h = HomeShortLiveDims.railHeight(context);
                  final cw = HomeShortLiveDims.cardWidth(context);
                  return Text('h=$h w=$cw');
                },
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      final label = find.textContaining('h=');
      expect(label, findsOneWidget);
      final text = tester.widget<Text>(label).data!;
      final h = double.parse(text.split(' ')[0].substring(2));
      expect(h, greaterThan(300));
    }
  });

  test('photo layout factors cohérents Home', () {
    expect(HomeExploreLayout.photoAspectRatio, greaterThan(0.7));
    expect(HomeExploreLayout.photoAspectRatio, lessThan(0.85));
    expect(
      HomeExploreLayout.photoFusionAspectRatio,
      equals(HomeExploreLayout.photoAspectRatio),
    );
    expect(HomeExploreLayout.photoWidthFactorFor(390), lessThan(0.62));
    expect(HomeExploreLayout.photoWidthFactorFor(390), greaterThan(0.45));
    expect(HomeExploreLayout.fuWriteWidthFactorFor(390), lessThan(1.0));
    expect(HomeExploreLayout.fuWriteWidthFactorFor(390), greaterThan(0.9));
  });

  testWidgets('carte live individuelle sans exception', (tester) async {
    final stream = LiveMockData.liveStreams.first;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 300,
            child: HomeLiveRecoCard(stream: stream),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text(stream.authorHandle), findsOneWidget);
    expect(find.text('LIVE'), findsOneWidget);
  });
}
