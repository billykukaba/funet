import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/features/home/presentation/widgets/home_short_live_dims.dart';

void main() {
  group('Short Lives premium (Module 4)', () {
    testWidgets('dimensions mobile : carte verticale immersive', (tester) async {
      late double width;
      late double height;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: Builder(
            builder: (context) {
              width = HomeShortLiveDims.cardWidth(context);
              height = HomeShortLiveDims.railHeight(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(width, 216);
      expect(height, 320);
      expect(height / width, greaterThan(1.3));
    });

    testWidgets('dimensions desktop : plus grandes', (tester) async {
      late double width;
      late double height;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(1280, 800)),
          child: Builder(
            builder: (context) {
              width = HomeShortLiveDims.cardWidth(context);
              height = HomeShortLiveDims.railHeight(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(width, greaterThanOrEqualTo(248));
      expect(height, greaterThanOrEqualTo(372));
    });

    test('catalogue Short Lives : plusieurs créateurs, sans doublon id', () {
      final clips = FlowMockData.recommendedShortLivesForHome(limit: 6);
      expect(clips, isNotEmpty);
      expect(clips.length, greaterThanOrEqualTo(4));
      expect(clips.every((c) => c.isShortLive), isTrue);

      final ids = clips.map((c) => c.id).toSet();
      expect(ids.length, clips.length);

      final authors = clips.map((c) => c.author).toSet();
      expect(authors.length, greaterThanOrEqualTo(3));
    });

    test('diversité : pas le même créateur en tête de file en rafale', () {
      final clips = FlowMockData.recommendedShortLivesForHome(limit: 5);
      if (clips.length < 3) return;
      // Les 3 premiers doivent provenir d’auteurs distincts (passe diversité).
      final firstAuthors =
          clips.take(3).map((c) => c.author.toLowerCase()).toSet();
      expect(firstAuthors.length, 3);
    });

    test('HITL : nouveaux Short Lives sans doublon source', () {
      FlowMockData.resetDynamicShortLivesForTest();
      final before = FlowMockData.shortLives.length;
      FlowMockData.addShortLivesFromEndedLive(
        sourceLiveId: 'live-test-m4',
        sourceTitle: 'Test live',
        mediaUrl: 'https://picsum.photos/seed/m4/1080/1920',
        author: '@TestCreator',
      );
      expect(FlowMockData.shortLives.length, before + 2);
      FlowMockData.addShortLivesFromEndedLive(
        sourceLiveId: 'live-test-m4',
        sourceTitle: 'Test live',
        mediaUrl: 'https://picsum.photos/seed/m4/1080/1920',
        author: '@TestCreator',
      );
      expect(FlowMockData.shortLives.length, before + 2);
      FlowMockData.resetDynamicShortLivesForTest();
    });

    test('durée courte disponible pour affichage', () {
      final clip = FlowMockData.shortLives.first;
      expect(clip.durationSeconds, isNotNull);
      expect(clip.durationSeconds!, lessThan(120));
    });
  });
}
