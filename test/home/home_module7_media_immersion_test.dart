import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/navigation/funet_hero_tags.dart';
import 'package:funet/features/home/presentation/widgets/home_photo_gallery.dart';
import 'package:funet/features/media/presentation/funet_media_viewer_page.dart';

void main() {
  group('Module 7 — Hero tags', () {
    test('media tag with index is unique per slot', () {
      expect(FunetHeroTags.media('p1'), 'funet-media-p1');
      expect(FunetHeroTags.media('p1', index: 0), 'funet-media-p1-0');
      expect(FunetHeroTags.media('p1', index: 2), 'funet-media-p1-2');
    });
  });

  group('Module 7 — gallery opens indexed viewer', () {
    testWidgets('onOpenIndex receives tapped index', (tester) async {
      int? opened;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 360,
              height: 200,
              child: HomePhotoGallery(
                imageUrls: const ['a', 'b', 'c'],
                onOpenIndex: (i) => opened = i,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      // Ignore NetworkImage failures in unit tests.
      // ignore: avoid_catching_errors
      while (true) {
        final ex = tester.takeException();
        if (ex == null) break;
      }

      final detectors = find.byType(GestureDetector);
      expect(detectors, findsWidgets);
      await tester.tap(detectors.first, warnIfMissed: false);
      await tester.pump();
      expect(opened, 0);
    });
  });

  group('Module 7 — media viewer API', () {
    testWidgets('open shows page counter for multi images', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: TextButton(
                  onPressed: () {
                    FunetMediaViewerPage.open(
                      context,
                      imageUrl: 'a',
                      imageUrls: const ['a', 'b'],
                      initialIndex: 0,
                      heroTag: 't',
                      heroTagForIndex: (i) => 't-$i',
                    );
                  },
                  child: const Text('open'),
                ),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      while (tester.takeException() != null) {}
      expect(find.text('1 / 2'), findsOneWidget);
      expect(find.byTooltip('Fermer'), findsOneWidget);
    });
  });
}
