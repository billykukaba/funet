import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/features/home/presentation/fullscreen/funet_fusion_photos_fullscreen.dart';
import 'package:funet/features/home/presentation/widgets/funet_fusion_photos_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_geometry.dart';
import 'package:funet/features/home/presentation/widgets/home_explore_layout.dart';
import 'package:funet/features/home/presentation/widgets/home_publication_card.dart';

const _kTinyPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

final Uint8List _png =
    Uri.parse('data:image/png;base64,$_kTinyPngBase64').data!.contentAsBytes();

class _MockHttpClient implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.isSetter ? null : super.noSuchMethod(invocation);
}

class _MockRequest implements HttpClientRequest {
  @override
  HttpHeaders get headers => _MockHeaders();

  @override
  Future<HttpClientResponse> close() async => _MockResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.isSetter ? null : super.noSuchMethod(invocation);
}

class _MockHeaders implements HttpHeaders {
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockResponse extends Stream<List<int>> implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  int get contentLength => _png.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([_png]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MockHttpClient();
}

List<String> _urls(int count) => [
      for (var i = 0; i < count; i++) 'https://example.com/f$i.png',
    ];

Publication _fusionPost(String id) => Publication(
      id: id,
      authorName: 'SkyRift',
      authorAvatar: 'https://example.com/avatar.png',
      type: PublicationType.photo,
      caption: 'Fusion Photos',
      mediaUrl: 'https://example.com/f0.png',
      likes: 100,
      comments: 10,
      shares: 2,
      views: 500,
    );

Future<void> _pumpMedia(
  WidgetTester tester,
  int count, {
  double width = 390,
  double height = 390,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: FunetTheme.theme,
      home: Scaffold(
        body: SizedBox(
          width: width,
          height: height,
          child: FunetFusionPhotosMedia(imageUrls: _urls(count)),
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _pumpCard(
  WidgetTester tester,
  String id, {
  Size size = const Size(390, 2400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: FunetTheme.theme,
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Builder(
          builder: (context) {
            final pad = HomeExploreLayout.feedHorizontalPadding(
              MediaQuery.sizeOf(context).width,
            );
            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: pad),
                child: HomePublicationCard(post: _fusionPost(id)),
              ),
            );
          },
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _openFullscreen(WidgetTester tester, {int count = 8}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: FunetTheme.theme,
      home: Builder(
        builder: (context) {
          return Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () {
                  FunetFusionPhotosFullscreenPage.open(
                    context,
                    post: _fusionPost('p5c'),
                    imageUrls: _urls(count),
                    initialIndex: 0,
                  );
                },
                child: const Text('open'),
              ),
            ),
          );
        },
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => HttpOverrides.global = _TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  test('géométrie canonique inset 7,44 + compteurs badge', () {
    expect(FunetFusionGeometry.validateGeometry(), isTrue);
    expect(FunetFusionGeometry.mediaWidth, 7.44);
    expect(FunetFusionGeometry.mediaHeight, 7.44);
    expect(FunetFusionGeometry.leftInset, 0.28);
    expect(FunetFusionGeometry.rightMargin, 0.28);
    expect(FunetFusionGeometry.ratio, 1.0);

    expect(FunetFusionGeometry.visiblePhotoCount(3), 3);
    expect(FunetFusionGeometry.hiddenPhotoCount(3), 0);
    expect(FunetFusionGeometry.visiblePhotoCount(4), 4);
    expect(FunetFusionGeometry.hiddenPhotoCount(4), 0);

    expect(FunetFusionGeometry.visiblePhotoCount(5), 5);
    expect(FunetFusionGeometry.hiddenPhotoCount(5), 0);

    expect(FunetFusionGeometry.visiblePhotoCount(6), 5);
    expect(FunetFusionGeometry.hiddenPhotoCount(6), 1);

    expect(FunetFusionGeometry.visiblePhotoCount(7), 5);
    expect(FunetFusionGeometry.hiddenPhotoCount(7), 2);

    expect(FunetFusionGeometry.visiblePhotoCount(8), 5);
    expect(FunetFusionGeometry.hiddenPhotoCount(8), 3);

    expect(FunetFusionGeometry.visiblePhotoCount(9), 5);
    expect(FunetFusionGeometry.hiddenPhotoCount(9), 4);

    expect(FunetFusionGeometry.visiblePhotoCount(10), 5);
    expect(FunetFusionGeometry.hiddenPhotoCount(10), 5);

    expect(FunetFusionGeometry.visiblePhotoCount(12), 5);
    expect(FunetFusionGeometry.hiddenPhotoCount(12), 7);
  });

  testWidgets('TEST 1 — 5 photos, aucun badge', (tester) async {
    await _pumpMedia(tester, 5);
    expect(find.byType(FunetFivePhotoFusion), findsOneWidget);
    expect(find.textContaining('+'), findsNothing);
    expect(find.byType(FunetFusionOverflowBadge), findsNothing);
    expect(
      find.descendant(
        of: find.byType(FunetFivePhotoFusion),
        matching: find.byType(Image),
      ),
      findsNWidgets(5),
    );
  });

  testWidgets('TEST 2 — 6 photos → 5 visibles +1', (tester) async {
    await _pumpMedia(tester, 6);
    expect(find.byType(FunetFivePhotoFusion), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(FunetFivePhotoFusion),
        matching: find.byType(Image),
      ),
      findsNWidgets(5),
    );
  });

  testWidgets('TEST 3 — 8 photos → 5 visibles +3', (tester) async {
    await _pumpMedia(tester, 8);
    expect(find.text('+3'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(FunetFivePhotoFusion),
        matching: find.byType(Image),
      ),
      findsNWidgets(5),
    );
  });

  testWidgets('TEST 4 — 10 photos → 5 visibles +5', (tester) async {
    await _pumpMedia(tester, 10);
    expect(find.text('+5'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(FunetFivePhotoFusion),
        matching: find.byType(Image),
      ),
      findsNWidgets(5),
    );
  });

  testWidgets('TEST 5 — 12 photos → 5 visibles +7', (tester) async {
    await _pumpMedia(tester, 12);
    expect(find.text('+7'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(FunetFivePhotoFusion),
        matching: find.byType(Image),
      ),
      findsNWidgets(5),
    );
  });

  testWidgets('grille 2|3 — proportions colonnes et lignes', (tester) async {
    await _pumpMedia(tester, 5, width: 400, height: 400);

    final media = tester.getRect(find.byType(FunetFivePhotoFusion));
    expect(media.width, closeTo(media.height, 0.5));

    final images = find.descendant(
      of: find.byType(FunetFivePhotoFusion),
      matching: find.byType(Image),
    );
    expect(images, findsNWidgets(5));

    final cells = [
      for (var i = 0; i < 5; i++) tester.getRect(images.at(i)),
    ];

    // Colonnes ≈ 50 % / 50 %.
    expect(cells[0].width, closeTo(media.width / 2, 3.0));
    expect(cells[2].width, closeTo(media.width / 2, 3.0));
    expect(cells[2].left, greaterThan(cells[0].right - 2));

    // Gauche 50 % / 50 % hauteur.
    expect(cells[0].height, closeTo(media.height / 2, 3.0));
    expect(cells[1].height, closeTo(media.height / 2, 3.0));
    expect(cells[1].top, greaterThan(cells[0].bottom - 2));

    // Droite ≈ ⅓ / ⅓ / ⅓.
    expect(cells[2].height, closeTo(media.height / 3, 4.0));
    expect(cells[3].height, closeTo(media.height / 3, 4.0));
    expect(cells[4].height, closeTo(media.height / 3, 4.0));
    expect(cells[3].top, greaterThan(cells[2].bottom - 2));
    expect(cells[4].top, greaterThan(cells[3].bottom - 2));

    // Badge sur dernière cellule (bas-droite) quand overflow.
    await _pumpMedia(tester, 8, width: 400, height: 400);
    final badge = tester.getRect(find.text('+3'));
    final last = tester.getRect(
      find
          .descendant(
            of: find.byType(FunetFivePhotoFusion),
            matching: find.byType(Image),
          )
          .at(4),
    );
    expect(badge.center.dx, closeTo(last.center.dx, 20));
    expect(badge.center.dy, closeTo(last.center.dy, 20));
  });

  testWidgets('TEST 6 — tap Fusion → visionneuse', (tester) async {
    await _pumpCard(tester, 'p5');
    expect(find.byType(FunetFusionPhotosMedia), findsOneWidget);
    expect(find.byType(FunetSinglePhotoGeometry), findsNothing);

    await tester.tap(
      find.ancestor(
        of: find.byType(FunetFusionPhotosMedia),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(FunetFusionPhotosFullscreenPage), findsOneWidget);
    expect(find.byKey(const Key('fusion-photo-pager')), findsOneWidget);
    expect(find.textContaining('/ 5'), findsOneWidget);
  });

  testWidgets('TEST 7/8 — swipe horizontal suivant / précédent', (tester) async {
    await _openFullscreen(tester, count: 8);

    expect(find.text('1 / 8'), findsOneWidget);

    await tester.fling(
      find.byKey(const Key('fusion-photo-pager')),
      const Offset(-400, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('2 / 8'), findsOneWidget);

    await tester.fling(
      find.byKey(const Key('fusion-photo-pager')),
      const Offset(400, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('1 / 8'), findsOneWidget);
  });

  testWidgets('TEST 9 — flèche retour ferme la visionneuse', (tester) async {
    await _openFullscreen(tester, count: 6);
    expect(find.byType(FunetFusionPhotosFullscreenPage), findsOneWidget);

    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();

    expect(find.byType(FunetFusionPhotosFullscreenPage), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('TEST 10 — ordre des photos conservé (URLs 0..4)', (tester) async {
    await _pumpMedia(tester, 7);
    final images = tester.widgetList<Image>(
      find.descendant(
        of: find.byType(FunetFivePhotoFusion),
        matching: find.byType(Image),
      ),
    );
    expect(images.length, 5);
    for (var i = 0; i < 5; i++) {
      final provider = images.elementAt(i).image as NetworkImage;
      expect(provider.url, 'https://example.com/f$i.png');
    }
  });

  testWidgets('TEST 11 — aucun overflow 320 / 390 / 800', (tester) async {
    for (final width in [320.0, 390.0, 800.0]) {
      tester.view.physicalSize = Size(width, width + 200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await _pumpMedia(tester, 10, width: width, height: width);
      expect(tester.takeException(), isNull);
      expect(find.byType(FunetFivePhotoFusion), findsOneWidget);
      expect(find.text('+5'), findsOneWidget);

      final media = tester.getRect(find.byType(FunetFivePhotoFusion));
      expect(media.width, closeTo(width, 0.5));
      expect(media.height, closeTo(width, 0.5));
    }
  });

  testWidgets('Home p5b / p5c — badge +1 / +3 · cadre inset', (tester) async {
    await _pumpCard(tester, 'p5b');
    expect(find.byType(FunetFivePhotoFusion), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    final mediaB = tester.getRect(find.byType(FunetFivePhotoFusion));
    final expectedB = FunetFusionGeometry.mediaWidth * (390 / 8.0);
    expect(mediaB.width, closeTo(expectedB, 1.5));
    expect(mediaB.left, greaterThan(6));
    expect(mediaB.right, lessThan(390 - 6));

    await _pumpCard(tester, 'p5c');
    expect(find.byType(FunetFivePhotoFusion), findsOneWidget);
    expect(find.text('+3'), findsOneWidget);
  });

  testWidgets('visionneuse expose toutes les photos (pas seulement 5)', (
    tester,
  ) async {
    await _openFullscreen(tester, count: 10);
    expect(find.text('1 / 10'), findsOneWidget);

    final pager = tester.widget<PageView>(
      find.byKey(const Key('fusion-photo-pager')),
    );
    expect(pager.controller!.position.maxScrollExtent, greaterThan(0));

    // Aller à la dernière.
    for (var i = 0; i < 9; i++) {
      await tester.fling(
        find.byKey(const Key('fusion-photo-pager')),
        const Offset(-400, 0),
        1200,
      );
      await tester.pumpAndSettle();
    }
    expect(find.text('10 / 10'), findsOneWidget);
  });
}
