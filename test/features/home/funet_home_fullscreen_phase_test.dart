import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/widgets/funet_controllable_video.dart';
import 'package:funet/core/widgets/funet_video_playback_mode.dart';
import 'package:funet/features/home/presentation/fullscreen/funet_home_fullscreen_page.dart';
import 'package:funet/features/home/presentation/widgets/funet_four_photo_fusion_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_fusion_photos_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_long_video_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_short_live.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_short_live_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_video_geometry.dart';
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

Publication _post({
  required String id,
  required PublicationType type,
  required String caption,
}) {
  return Publication(
    id: id,
    authorName: 'SkyRift',
    authorAvatar: 'https://example.com/avatar.png',
    type: type,
    caption: caption,
    mediaUrl: 'https://example.com/media.png',
    likes: 12,
    comments: 3,
    shares: 1,
    views: 40,
  );
}

Future<void> _pumpCard(WidgetTester tester, Publication post) async {
  tester.view.physicalSize = const Size(390, 1600);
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
  await tester.pump();
}

void _expectBottomReactions(WidgetTester tester) {
  for (final label in ['Like', 'Commentaire', 'Partager', 'Télécharger']) {
    expect(find.text(label), findsOneWidget);
  }
  final like = tester.getRect(find.text('Like'));
  final comment = tester.getRect(find.text('Commentaire'));
  final share = tester.getRect(find.text('Partager'));
  final download = tester.getRect(find.text('Télécharger'));
  expect(comment.left, greaterThan(like.right - 4));
  expect(share.left, greaterThan(comment.right - 4));
  expect(download.left, greaterThan(share.right - 4));
  final height = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  expect(like.center.dy, greaterThan(height * 0.7));
}

void main() {
  setUpAll(() => HttpOverrides.global = _TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  test('géométries Home officielles inchangées', () {
    expect(FunetHomeShortLiveGeometry.validateGeometry(), isTrue);
    expect(FunetHomeShortLiveGeometry.itemWidth, 3.35);
    expect(FunetHomeShortLiveGeometry.itemHeight, 5.00);
    expect(FunetHomeShortLiveGeometry.itemSpacing, 0.20);
    expect(FunetHomeShortLiveGeometry.sideInset, 0.55);
    expect(FunetFusionGeometry.maxVisiblePhotos, 5);
    expect(FunetFusionGeometry.columnRatio, 0.50);
    expect(FunetHomeGeometry.phoneWidth, 8);
    expect(FunetHomeVideoGeometry.maxHomeVideoDuration, const Duration(minutes: 30));
  });

  testWidgets('photo Home → plein écran, réactions en bas', (tester) async {
    await _pumpCard(
      tester,
      _post(id: 'photo-1', type: PublicationType.photo, caption: 'Une photo'),
    );
    final photo = find.byType(FunetSinglePhotoGeometry);
    await tester.ensureVisible(photo);
    await tester.tap(photo);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(FunetHomeFullscreenPage), findsOneWidget);
    final page = tester.widget<FunetHomeFullscreenPage>(
      find.byType(FunetHomeFullscreenPage),
    );
    expect(page.type, FunetHomeFullscreenType.photo);
    _expectBottomReactions(tester);
  });

  testWidgets('vidéo courte et longue → plein écran, réactions en bas',
      (tester) async {
    await _pumpCard(
      tester,
      _post(
        id: 'vid-short',
        type: PublicationType.longVideo,
        caption: '0:45\nClip court',
      ),
    );
    expect(find.byType(FunetHomeVideoPublication), findsOneWidget);
    final shortVideo = find.byType(FunetControllableVideo);
    await tester.ensureVisible(shortVideo);
    tester
        .widget<GestureDetector>(
          find.descendant(
            of: shortVideo,
            matching: find.byType(GestureDetector),
          ).at(1),
        )
        .onTap
        ?.call();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(FunetHomeFullscreenPage), findsOneWidget);
    expect(
      tester
          .widget<FunetHomeFullscreenPage>(find.byType(FunetHomeFullscreenPage))
          .type,
      FunetHomeFullscreenType.shortVideo,
    );
    final full = tester.widget<FunetControllableVideo>(
      find.descendant(
        of: find.byType(FunetHomeFullscreenPage),
        matching: find.byType(FunetControllableVideo),
      ),
    );
    expect(full.playbackMode, FunetVideoPlaybackMode.fullscreenFullPlayback);
    _expectBottomReactions(tester);

    await tester.tap(find.byTooltip('Fermer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(FunetHomeFullscreenPage), findsNothing);

    await _pumpCard(
      tester,
      _post(
        id: 'vid-long',
        type: PublicationType.longVideo,
        caption: '1:10:00\nFilm',
      ),
    );
    expect(find.byType(FunetHomeLongVideoPublication), findsOneWidget);
    final longVideo = find.byType(FunetControllableVideo);
    await tester.ensureVisible(longVideo);
    tester
        .widget<GestureDetector>(
          find.descendant(
            of: longVideo,
            matching: find.byType(GestureDetector),
          ).at(1),
        )
        .onTap
        ?.call();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      tester
          .widget<FunetHomeFullscreenPage>(find.byType(FunetHomeFullscreenPage))
          .type,
      FunetHomeFullscreenType.longVideo,
    );
    _expectBottomReactions(tester);
  });

  testWidgets('Short Live swipe reste en plein écran puis revient',
      (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: TickerMode(
            enabled: false,
            child: FunetHomeShortLiveRow(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byType(FunetHomeShortLiveCard).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(FunetShortLiveFullscreenPage), findsOneWidget);
    expect(find.text('1/6'), findsOneWidget);
    _expectBottomReactions(tester);

    await tester.drag(find.byType(PageView), const Offset(-500, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(FunetShortLiveFullscreenPage), findsOneWidget);
    expect(find.byType(FunetHomeFullscreenPage), findsOneWidget);
    expect(find.text('2/6'), findsOneWidget);
    expect(find.byType(FunetHomeShortLiveRow), findsNothing);

    await tester.tap(find.byTooltip('Fermer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(FunetHomeShortLiveRow), findsOneWidget);
    expect(find.byType(FunetHomeFullscreenPage), findsNothing);
  });

  Future<void> openFusion(WidgetTester tester, String id) async {
    await _pumpCard(
      tester,
      _post(id: id, type: PublicationType.photo, caption: 'Fusion Photos'),
    );
    final surface = find.byType(
      id == 'p7' ? FunetFourPhotoGrid : FunetFusionPhotosMedia,
    );
    expect(surface, findsOneWidget);
    await tester.tap(
      find.ancestor(of: surface, matching: find.byType(InkWell)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('Fusion 4 photos → composition et réactions en bas', (tester) async {
    await openFusion(tester, 'p7');
    expect(find.byType(FunetFourPhotoGrid), findsWidgets);
    expect(find.textContaining('/ 4'), findsOneWidget);
    _expectBottomReactions(tester);
  });

  testWidgets('Fusion 5 photos → visionneuse immersive et réactions en bas',
      (tester) async {
    await openFusion(tester, 'p5');
    // Home garde la grille 2|3 ; plein écran = PageView immersif.
    expect(find.byKey(const Key('fusion-photo-pager')), findsOneWidget);
    expect(find.textContaining('/ 5'), findsOneWidget);
    _expectBottomReactions(tester);
  });

  testWidgets('Fusion 8 photos → photos supplémentaires accessibles',
      (tester) async {
    await openFusion(tester, 'p5c');
    expect(find.textContaining('/ 8'), findsOneWidget);
    expect(find.byKey(const Key('fusion-photo-pager')), findsOneWidget);
    final pager = find.byKey(const Key('fusion-photo-pager'));
    for (var step = 0; step < 7; step++) {
      await tester.drag(pager, const Offset(-500, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
    }
    expect(find.textContaining('8 / 8'), findsOneWidget);
    expect(find.byType(FunetHomeFullscreenPage), findsOneWidget);
  });

  testWidgets('FuTexte ne reçoit pas la barre plein écran', (tester) async {
    await _pumpCard(
      tester,
      _post(
        id: 'fu-1',
        type: PublicationType.fuText,
        caption: 'Un texte FUNET\nhttps://funet.app',
      ),
    );
    expect(find.byType(FunetHomeFullscreenPage), findsNothing);
    await tester.tap(find.textContaining('Un texte FUNET'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(FunetHomeFullscreenPage), findsNothing);
    expect(find.text('Télécharger'), findsNothing);
  });
}
