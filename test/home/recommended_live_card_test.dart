import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/features/home/presentation/widgets/recommended_live_dims.dart';

void main() {
  group('Live Recommender premium (Module 3)', () {
    testWidgets('dimensions mobile : carte large immersive', (tester) async {
      late double width;
      late double height;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: Builder(
            builder: (context) {
              width = RecommendedLiveDims.cardWidth(context);
              height = RecommendedLiveDims.railHeight(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(width, 312);
      expect(height, 228);
      expect(width, greaterThan(280));
    });

    testWidgets('dimensions desktop : plus grandes', (tester) async {
      late double width;
      late double height;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(1280, 800)),
          child: Builder(
            builder: (context) {
              width = RecommendedLiveDims.cardWidth(context);
              height = RecommendedLiveDims.railHeight(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(width, greaterThanOrEqualTo(352));
      expect(height, greaterThanOrEqualTo(256));
    });

    test('recommandation Home : un et plusieurs lives', () {
      final one = LiveMockData.recommendedForHome(limit: 1);
      final many = LiveMockData.recommendedForHome(limit: 6);
      expect(one, hasLength(1));
      expect(many.length, greaterThanOrEqualTo(4));
      expect(one.first.mediaUrl, isNotEmpty);
      expect(one.first.viewerCount, greaterThan(0));
    });

    test('raison affichée seulement si signal clair', () {
      final preferred = LiveMockData.liveStreams
          .firstWhere((s) => s.authorHandle == '@AikoVibe');
      expect(LiveMockData.homeRecommendReason(preferred), isNotNull);

      final popular = LiveMockData.liveStreams
          .firstWhere((s) => s.viewerCount >= 8000);
      expect(LiveMockData.homeRecommendReason(popular), isNotNull);
    });

    test('pas d’autoplay dans le modèle Home (preview = mediaUrl image)', () {
      for (final s in LiveMockData.recommendedForHome()) {
        expect(s.mediaUrl, startsWith('http'));
      }
    });
  });
}
