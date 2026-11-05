import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/widgets/funet_controllable_video.dart';
import 'package:funet/features/home/presentation/widgets/funet_fuwrite_geometry.dart';
import 'package:funet/features/home/presentation/widgets/home_explore_layout.dart';
import 'package:funet/features/home/presentation/widgets/home_publication_card.dart';
import 'package:funet/features/home/presentation/widgets/home_reaction_cluster.dart';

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

Publication _fuText({
  required String id,
  required String caption,
  String mediaUrl = '',
}) =>
    Publication(
      id: id,
      authorName: 'NovaPulse',
      authorAvatar: 'https://example.com/avatar.png',
      type: PublicationType.fuText,
      caption: caption,
      mediaUrl: mediaUrl,
      likes: 1200,
      comments: 48,
      shares: 12,
      views: 5400,
    );

Future<void> _pump(
  WidgetTester tester,
  Publication post, {
  double width = 390,
}) async {
  tester.view.physicalSize = Size(width, 2800);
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

Rect _mediaRect(WidgetTester tester) {
  final neon = find.byWidgetPredicate(
    (w) => w.runtimeType.toString() == '_NeonMediaBorder',
  );
  expect(neon, findsOneWidget);
  return tester.getRect(neon);
}

void main() {
  setUpAll(() => HttpOverrides.global = _TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  test('0,34 + 0,88 + 0,16 + 6,26 + 0,36 = 8', () {
    expect(FunetFuWriteGeometry.validateGeometry(), isTrue);
    expect(FunetFuWriteGeometry.contentWidth, 6.26);
    expect(FunetFuWriteGeometry.leftMargin, 0.34);
    expect(FunetFuWriteGeometry.rightMargin, 0.36);
  });

  test('photo : ratio 336/224 · height ≈ 4,173', () {
    expect(FunetFuWriteGeometry.photoAspectRatio, 336 / 224);
    expect(
      FunetFuWriteGeometry.photoHeight,
      closeTo(4.173, 0.001),
    );
    expect(
      FunetFuWriteGeometry.contentWidth / FunetFuWriteGeometry.photoHeight,
      closeTo(336 / 224, 0.000001),
    );
    expect(
      FunetFuWriteGeometry.mediaHeightFor(FunetFuWriteMediaKind.photo),
      FunetFuWriteGeometry.photoHeight,
    );
  });

  test('vidéo : ratio 335/190 · height ≈ 3,551', () {
    expect(FunetFuWriteGeometry.videoAspectRatio, 335 / 190);
    expect(
      FunetFuWriteGeometry.videoHeight,
      closeTo(3.551, 0.001),
    );
    expect(
      FunetFuWriteGeometry.contentWidth / FunetFuWriteGeometry.videoHeight,
      closeTo(335 / 190, 0.000001),
    );
    expect(
      FunetFuWriteGeometry.mediaHeightFor(FunetFuWriteMediaKind.video),
      FunetFuWriteGeometry.videoHeight,
    );
  });

  test('texte seul : pas de hauteur média', () {
    expect(
      FunetFuWriteGeometry.mediaHeightFor(FunetFuWriteMediaKind.none),
      0,
    );
  });

  testWidgets('FORMAT 1 photo — ratio 1,5 dans le feed', (tester) async {
    await _pump(
      tester,
      _fuText(
        id: 'fw-photo',
        caption: 'A night session in Lagos.\nNight lights\nFrom funet.app',
        mediaUrl: 'https://example.com/photo.png',
      ),
    );
    final media = _mediaRect(tester);
    expect(media.width / media.height, closeTo(336 / 224, 0.02));
    expect(find.byType(HomeReactionCluster), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FORMAT 2 vidéo — ratio ≈ 1,763', (tester) async {
    await _pump(
      tester,
      _fuText(
        id: 'fw-video',
        caption:
            'A reusable stage changes how a live set reaches the city.\n12:40',
        mediaUrl: 'https://example.com/video.png',
      ),
    );
    expect(find.byType(FunetControllableVideo), findsOneWidget);
    final media = _mediaRect(tester);
    expect(media.width / media.height, closeTo(335 / 190, 0.02));
    expect(tester.takeException(), isNull);
  });

  testWidgets('FORMAT 3 texte — pas de cadre média', (tester) async {
    await _pump(
      tester,
      _fuText(
        id: 'fw-text',
        caption: 'Virality follows authenticity.\nfunet.app/futext',
      ),
    );
    expect(
      find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == '_NeonMediaBorder',
      ),
      findsNothing,
    );
    expect(find.byType(FunetControllableVideo), findsNothing);
    expect(find.byType(HomeReactionCluster), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 390.0, 800.0]) {
    testWidgets('responsive FuWrite @ ${width.toInt()} px', (tester) async {
      for (final post in [
        _fuText(
          id: 'r-photo-$width',
          caption: 'Photo caption line.\nBanner line\nFrom funet.app',
          mediaUrl: 'https://example.com/p.png',
        ),
        _fuText(
          id: 'r-video-$width',
          caption: 'Video caption with enough text for layout.\n03:20',
          mediaUrl: 'https://example.com/v.png',
        ),
        _fuText(
          id: 'r-text-$width',
          caption: 'Text only FuWrite.\nfunet.app/x',
        ),
      ]) {
        await _pump(tester, post, width: width);
        expect(tester.takeException(), isNull);
        expect(find.byType(HomePublicationCard), findsOneWidget);
      }
    });
  }

  testWidgets('photo Home ne passe pas par FuWrite geometry media',
      (tester) async {
    await _pump(
      tester,
      const Publication(
        id: 'p-photo',
        authorName: 'Mila',
        authorAvatar: 'https://example.com/a.png',
        type: PublicationType.photo,
        caption: 'Street fashion short caption.',
        mediaUrl: 'https://example.com/photo.png',
        likes: 1,
        comments: 1,
        shares: 1,
        views: 1,
      ),
    );
    expect(find.byType(FunetControllableVideo), findsNothing);
    // Photo simple uses FunetSinglePhotoGeometry, not FuWrite media height.
    expect(tester.takeException(), isNull);
  });
}
