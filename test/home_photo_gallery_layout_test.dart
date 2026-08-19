import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/features/home/presentation/widgets/home_photo_gallery.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Widget wrap(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(width: 360, child: child),
        ),
      ),
    );
  }

  testWidgets('fusion 2 photos : deux images côte à côte, pas de PageView',
      (tester) async {
    await tester.pumpWidget(
      wrap(
        const HomePhotoGallery(
          imageUrls: [
            'https://picsum.photos/seed/a/200/200',
            'https://picsum.photos/seed/b/200/200',
          ],
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(PageView), findsNothing);
    expect(find.byType(Image), findsNWidgets(2));
  });

  testWidgets('fusion 3+ : PageView + indicateurs de points', (tester) async {
    await tester.pumpWidget(
      wrap(
        const HomePhotoGallery(
          imageUrls: [
            'https://picsum.photos/seed/a/200/200',
            'https://picsum.photos/seed/b/200/200',
            'https://picsum.photos/seed/c/200/200',
            'https://picsum.photos/seed/d/200/200',
          ],
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(PageView), findsOneWidget);
  });
}
