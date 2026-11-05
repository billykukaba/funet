import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/features/home/presentation/widgets/funet_four_photo_fusion_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_fusion_photos_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_multi_photo_geometry.dart';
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

Publication _photo(String id) => Publication(
      id: id,
      authorName: 'Sky Nova',
      authorAvatar: 'https://example.com/a.png',
      type: PublicationType.photo,
      caption: 'Gallery',
      mediaUrl: 'https://example.com/m.png',
      likes: 10,
      comments: 2,
      shares: 1,
      views: 100,
    );

Future<void> _pumpCard(WidgetTester tester, Publication post) async {
  tester.view.physicalSize = const Size(390, 3200);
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
            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: pad),
                child: HomePublicationCard(post: post),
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

  test('radii 2 photos : jonctions internes non nulles', () {
    const o = 12.0;
    const i = 12.0;
    final left = FunetPhotoGridCellRadii.twoLeft(o, i);
    final right = FunetPhotoGridCellRadii.twoRight(o, i);
    expect(left.topRight, const Radius.circular(i));
    expect(left.bottomRight, const Radius.circular(i));
    expect(left.topLeft, const Radius.circular(o));
    expect(right.topLeft, const Radius.circular(i));
    expect(right.topRight, const Radius.circular(o));
  });

  test('radii 3 / 4 / 5 : positions distinctes', () {
    const o = 10.0;
    const i = 10.0;
    expect(
      FunetPhotoGridCellRadii.threeRightTop(o, i).topRight,
      const Radius.circular(o),
    );
    expect(
      FunetPhotoGridCellRadii.threeRightBottom(o, i).bottomRight,
      const Radius.circular(o),
    );
    expect(
      FunetPhotoGridCellRadii.fourTopLeft(o, i).topLeft,
      const Radius.circular(o),
    );
    expect(
      FunetPhotoGridCellRadii.fiveRightMid(o, i),
      BorderRadius.circular(i),
    );
    expect(
      FunetPhotoGridCellRadii.fiveRightBottom(o, i).bottomRight,
      const Radius.circular(o),
    );
  });

  testWidgets('2 photos : 2 clips cellules + structure inchangée',
      (tester) async {
    await _pumpCard(tester, _photo('p8b'));
    expect(HomeExploreLayout.galleryUrlsFor(_photo('p8b')).length, 2);
    expect(find.byType(FunetPhotoGridCellClip), findsNWidgets(2));

    final scale = FunetMultiPhotoGeometry.scaleFor(390);
    final mediaW = FunetMultiPhotoGeometry.twoMediaWidth * scale;
    final clips = tester.widgetList<FunetPhotoGridCellClip>(
      find.byType(FunetPhotoGridCellClip),
    );
    expect(clips.first.borderRadius.topRight.x, greaterThan(0));
    expect(clips.last.borderRadius.topLeft.x, greaterThan(0));

    final outer = tester.getRect(find.byType(ClipRRect).first);
    expect(outer.width, closeTo(mediaW, 1.0));
    expect(FunetMultiPhotoGeometry.twoLeftInset, 0.32);
    expect(tester.takeException(), isNull);
  });

  testWidgets('3 photos : 3 clips cellules', (tester) async {
    await _pumpCard(tester, _photo('p8'));
    expect(find.byType(FunetPhotoGridCellClip), findsNWidgets(3));
    expect(FunetMultiPhotoGeometry.threeLeftInset, 0.28);
    expect(tester.takeException(), isNull);
  });

  testWidgets('4 photos : 4 clips cellules', (tester) async {
    await _pumpCard(tester, _photo('p7'));
    expect(find.byType(FunetFourPhotoGrid), findsOneWidget);
    expect(find.byType(FunetPhotoGridCellClip), findsNWidgets(4));
    expect(HomeExploreLayout.galleryUrlsFor(_photo('p7')).length, 4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('5+ photos Fusion : 5 clips + badge +N', (tester) async {
    await _pumpCard(tester, _photo('p5b'));
    expect(find.byType(FunetFivePhotoFusion), findsOneWidget);
    expect(find.byType(FunetPhotoGridCellClip), findsNWidgets(5));
    final urls = HomeExploreLayout.galleryUrlsFor(_photo('p5b'));
    expect(urls.length, 6);
    final hidden = FunetFusionGeometry.hiddenPhotoCount(urls.length);
    expect(hidden, 1);
    expect(find.text('+$hidden'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
