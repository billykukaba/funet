import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/fullscreen/funet_fusion_photos_fullscreen.dart';
import 'package:funet/features/home/presentation/widgets/funet_four_photo_fusion_geometry.dart';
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

const _urls = [
  'https://example.com/a.png',
  'https://example.com/b.png',
  'https://example.com/c.png',
  'https://example.com/d.png',
];

const _reactions = [
  ReactionAction(kind: ReactionKind.like, label: '15K'),
  ReactionAction(kind: ReactionKind.comment, label: '920'),
  ReactionAction(kind: ReactionKind.share, label: '310'),
  ReactionAction(kind: ReactionKind.download, label: '40'),
  ReactionAction(kind: ReactionKind.more, label: ''),
];

Publication _post(String id) => Publication(
      id: id,
      authorName: 'Mila Craft',
      authorAvatar: 'https://example.com/avatar.png',
      type: PublicationType.photo,
      caption: 'Collection Photo Lagos.',
      mediaUrl: _urls.first,
      likes: 6400,
      comments: 210,
      shares: 88,
      views: 19000,
    );

Future<void> _pumpIsolated(
  WidgetTester tester, {
  double width = 390,
}) async {
  tester.view.physicalSize = Size(width, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: FunetTheme.theme,
      home: Scaffold(
        body: Builder(
          builder: (context) {
            final pad = HomeExploreLayout.feedHorizontalPadding(
              MediaQuery.sizeOf(context).width,
            );
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: FunetFourPhotoMedia(
                imageUrls: _urls,
                reactions: _reactions,
              ),
            );
          },
        ),
      ),
    ),
  );
  await tester.pump();
}

Future<void> _pumpCard(WidgetTester tester, String id) async {
  tester.view.physicalSize = const Size(390, 2400);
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
                child: HomePublicationCard(post: _post(id)),
              ),
            );
          },
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  setUpAll(() => HttpOverrides.global = _TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  test('géométrie inset 7,44 × 7,44 · cases ≈ 3,72', () {
    expect(FunetFourPhotoFusionGeometry.validateGeometry(), isTrue);
    expect(FunetFourPhotoFusionGeometry.mediaWidth, 7.44);
    expect(FunetFourPhotoFusionGeometry.mediaHeight, 7.44);
    expect(FunetFourPhotoFusionGeometry.leftInset, 0.28);
    expect(FunetFourPhotoFusionGeometry.rightMargin, 0.28);
    expect(FunetFourPhotoFusionGeometry.ratio, 1.0);
    expect(FunetFourPhotoFusionGeometry.cellWidth, closeTo(3.72, 1e-9));
    expect(FunetFourPhotoFusionGeometry.cellHeight, closeTo(3.72, 1e-9));
  });

  test('réactions = mêmes dimensions Home', () {
    expect(
      FunetFourPhotoFusionGeometry.reactionDiameter,
      FunetHomeGeometry.reactionDiameter,
    );
    expect(
      FunetFourPhotoFusionGeometry.reactionIconSize,
      FunetHomeGeometry.reactionIconSize,
    );
    expect(
      FunetFourPhotoFusionGeometry.reactionGap,
      FunetHomeGeometry.reactionVerticalGap,
    );
  });

  testWidgets('4 photos — grille 2×2 inset 7,44, cases égales, pas de +N',
      (tester) async {
    await _pumpIsolated(tester);

    expect(find.byType(FunetFourPhotoGrid), findsOneWidget);
    expect(find.byType(FunetFourPhotoCell), findsNWidgets(4));
    expect(find.textContaining('+'), findsNothing);
    expect(find.byType(FunetFusionOverflowBadge), findsNothing);
    expect(find.byType(FunetFivePhotoFusion), findsNothing);

    final images = find.descendant(
      of: find.byType(FunetFourPhotoGrid),
      matching: find.byType(Image),
    );
    expect(images, findsNWidgets(4));

    final grid = tester.getRect(find.byType(FunetFourPhotoGrid));
    final scale = FunetFourPhotoFusionGeometry.scaleFor(390);
    final expectedMedia =
        FunetFourPhotoFusionGeometry.mediaWidth * scale;
    expect(grid.width, closeTo(grid.height, 0.5));
    expect(grid.width, closeTo(expectedMedia, 1.0));
    expect(grid.left, closeTo(
      FunetFourPhotoFusionGeometry.leftInsetFor(390),
      2.0,
    ));

    final cells = [
      for (var i = 0; i < 4; i++) tester.getRect(images.at(i)),
    ];

    final expectedCell = FunetFourPhotoFusionGeometry.cellWidthFor(390);

    for (final cell in cells) {
      expect(cell.width, closeTo(expectedCell, 1.5));
      expect(cell.height, closeTo(expectedCell, 1.5));
    }

    // Disposition 2 × 2.
    expect(cells[1].left, greaterThan(cells[0].right - 2));
    expect(cells[2].top, greaterThan(cells[0].bottom - 2));
    expect(cells[3].left, greaterThan(cells[2].right - 2));

    // Cadre extérieur + 4 clips de jonction par cellule.
    final outerClip = tester.widget<ClipRRect>(
      find.descendant(
        of: find.byType(FunetFourPhotoGrid),
        matching: find.byType(ClipRRect),
      ).first,
    );
    expect(outerClip.borderRadius, isNot(BorderRadius.zero));
    expect(find.byType(FunetPhotoGridCellClip), findsNWidgets(4));
  });

  testWidgets('réactions horizontales alignées au cadre · cercles coplanaires',
      (tester) async {
    await _pumpIsolated(tester);

    final grid = tester.getRect(find.byType(FunetFourPhotoGrid));
    final row = tester.getRect(find.byType(FunetFourPhotoReactionRow));
    expect(row.top, greaterThanOrEqualTo(grid.bottom - 0.5));

    final reactions = find.descendant(
      of: find.byType(FunetFourPhotoReactionRow),
      matching: find.byType(FunetHomeReaction),
    );
    expect(reactions, findsNWidgets(5));

    const scale = 390 / 8.0;
    final first = tester.getRect(reactions.first);
    expect(first.left, closeTo(grid.left, 3.0));
    expect(
      first.width,
      closeTo(FunetHomeGeometry.reactionItemWidth * scale, 0.5),
    );

    // Centres des cercles : même Y.
    final diameter = FunetHomeGeometry.reactionDiameter * scale;
    double? yRef;
    for (final el in reactions.evaluate()) {
      final box = el.renderObject! as RenderBox;
      final top = box.localToGlobal(Offset.zero).dy;
      final cy = top + diameter / 2;
      yRef ??= cy;
      expect(cy, closeTo(yRef, 0.6));
    }
  });

  testWidgets('Home p7 — 4 photos inset + clic plein écran', (tester) async {
    await _pumpCard(tester, 'p7');

    expect(find.byType(FunetFourPhotoMedia), findsOneWidget);
    expect(find.byType(FunetFourPhotoGrid), findsOneWidget);
    expect(find.byType(FunetFivePhotoFusion), findsNothing);

    final grid = tester.getRect(find.byType(FunetFourPhotoGrid));
    final expected =
        FunetFourPhotoFusionGeometry.mediaWidth * (390 / 8.0);
    expect(grid.width, closeTo(expected, 1.5));
    expect(grid.height, closeTo(expected, 1.5));
    expect(grid.left, greaterThan(6));
    expect(grid.right, lessThan(390 - 6));

    await tester.tap(
      find.ancestor(
        of: find.byType(FunetFourPhotoGrid),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(FunetFusionPhotosFullscreenPage), findsOneWidget);
    expect(find.textContaining('/ 4'), findsOneWidget);
  });

  testWidgets('responsive 320 / 390 / 428 — carré inset sans overflow',
      (tester) async {
    for (final width in [320.0, 390.0, 428.0]) {
      await _pumpIsolated(tester, width: width);
      expect(tester.takeException(), isNull);

      final grid = tester.getRect(find.byType(FunetFourPhotoGrid));
      final expected =
          FunetFourPhotoFusionGeometry.mediaWidth * (width / 8.0);
      expect(grid.width, closeTo(expected, 1.0));
      expect(grid.height, closeTo(expected, 1.0));
      expect(grid.left, greaterThan(6));
      expect(grid.right, lessThan(width - 6));

      final cellW = FunetFourPhotoFusionGeometry.cellWidthFor(width);
      final images = find.descendant(
        of: find.byType(FunetFourPhotoGrid),
        matching: find.byType(Image),
      );
      final cell = tester.getRect(images.first);
      expect(cell.width, closeTo(cellW, 1.5));
      expect(cell.height, closeTo(cellW, 1.5));
    }
  });
}
