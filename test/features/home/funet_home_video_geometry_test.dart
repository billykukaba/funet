import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/widgets/funet_controllable_video.dart';
import 'package:funet/core/widgets/like_reaction_button.dart';
import 'package:funet/core/widgets/reactions/funet_like_icon.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_video_geometry.dart';
import 'package:funet/features/home/presentation/widgets/home_explore_layout.dart';
import 'package:funet/features/home/presentation/widgets/home_horizontal_video_carousel.dart';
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

Publication _video(String id, String caption) => Publication(
      id: id,
      authorName: 'Luca Motion',
      authorAvatar: 'https://example.com/avatar.png',
      type: PublicationType.longVideo,
      caption: caption,
      mediaUrl: 'https://example.com/video.png',
      likes: 240,
      comments: 18,
      shares: 5,
      views: 8900,
    );

Future<void> _pumpVideo(
  WidgetTester tester,
  Publication post, {
  double width = 390,
}) async {
  tester.view.physicalSize = Size(width, 3200);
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

void _expectVideoGeometry(WidgetTester tester, {required double width}) {
  final scale = width / FunetHomeVideoGeometry.phoneWidth;

  final geometry = find.byType(FunetHomeVideoPublication);
  expect(geometry, findsOneWidget);

  final block = tester.getRect(geometry);
  expect(block.width, closeTo(width, 0.5));
  expect(
    block.height,
    closeTo(FunetHomeVideoGeometry.videoHeight * scale, 0.5),
  );

  final media = tester.getRect(
    find.descendant(of: geometry, matching: find.byType(ClipRRect)),
  );
  expect(media.left, closeTo(FunetHomeVideoGeometry.leftSpace * scale, 0.5));
  expect(media.width, closeTo(FunetHomeVideoGeometry.videoWidth * scale, 0.5));
  expect(
    media.height,
    closeTo(FunetHomeVideoGeometry.videoHeight * scale, 0.5),
  );
  expect(
    media.width / media.height,
    closeTo(FunetHomeVideoGeometry.videoAspectRatio, 0.01),
  );

  final column = tester.getRect(find.byType(FunetHomeVideoReactionColumn));
  expect(
    column.width,
    closeTo(FunetHomeVideoGeometry.reactionSpace * scale, 0.5),
  );
  expect(
    column.height,
    closeTo(FunetHomeVideoGeometry.videoHeight * scale, 0.5),
  );
  expect(column.left, greaterThan(media.left));
  expect(column.right, lessThan(media.right));
  expect(column.right, closeTo(media.right - 10, 1));

  final clip = tester.widget<ClipRRect>(
    find.descendant(of: geometry, matching: find.byType(ClipRRect)),
  );
  expect(
    clip.borderRadius,
    BorderRadius.circular(FunetHomeVideoGeometry.cornerRadius * scale),
  );

  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(() => HttpOverrides.global = _TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  test('même grille horizontale que la photo · 0,30+6,28+0,14+1,28=8', () {
    expect(FunetHomeVideoGeometry.validateWidth(), isTrue);
    expect(FunetHomeVideoGeometry.leftSpace, FunetHomeGeometry.leftSpace);
    expect(FunetHomeVideoGeometry.videoWidth, FunetHomeGeometry.contentWidth);
    expect(
      FunetHomeVideoGeometry.contentReactionGap,
      FunetHomeGeometry.contentReactionGap,
    );
    expect(
      FunetHomeVideoGeometry.reactionSpace,
      FunetHomeGeometry.reactionSpace,
    );
    expect(
      FunetHomeVideoGeometry.cornerRadius,
      closeTo(FunetHomeVideoGeometry.videoWidth * 0.05, 1e-9),
    );
  });

  test('ratio hauteur/largeur 1,8 · hauteur dérivée de videoWidth', () {
    expect(FunetHomeVideoGeometry.videoHeightOverWidth, 1.8);
    expect(FunetHomeVideoGeometry.videoAspectRatio, closeTo(1 / 1.8, 1e-9));
    expect(
      FunetHomeVideoGeometry.videoHeight,
      closeTo(FunetHomeVideoGeometry.videoWidth * 1.8, 0.000001),
    );
    expect(
      FunetHomeVideoGeometry.videoWidth /
          FunetHomeVideoGeometry.videoAspectRatio,
      closeTo(FunetHomeVideoGeometry.videoHeight, 0.000001),
    );
    expect(
      FunetHomeVideoGeometry.videoHeight / FunetHomeVideoGeometry.videoWidth,
      closeTo(1.8, 0.000001),
    );
  });

  test('seuil < 30 minutes', () {
    expect(
      FunetHomeVideoGeometry.isUnderThirtyMinutes(const Duration(minutes: 29)),
      isTrue,
    );
    expect(
      FunetHomeVideoGeometry.isUnderThirtyMinutes(const Duration(minutes: 30)),
      isFalse,
    );
  });

  testWidgets('vidéo Home < 30 min — cadre standard 1,8', (tester) async {
    await _pumpVideo(tester, _video('v-short', 'Clip rapide.'));
    _expectVideoGeometry(tester, width: 390);
  });

  for (final width in [320.0, 390.0, 800.0]) {
    testWidgets('responsive vidéo courte @ ${width.toInt()} px',
        (tester) async {
      await _pumpVideo(
        tester,
        _video('v-r-$width', 'Clip rapide.'),
        width: width,
      );
      _expectVideoGeometry(tester, width: width);
    });
  }

  testWidgets('courte / moyenne / plusieurs descriptions = même géométrie',
      (tester) async {
    const captions = [
      'Clip rapide.',
      'Une journée magnifique au bord du fleuve avec toute l’équipe, '
          'on prépare déjà la prochaine sortie FUNET.',
      'Retour sur notre semaine.\nDétails sur funet.app\nLa semaine qui a tout changé',
    ];

    for (final caption in captions) {
      await _pumpVideo(tester, _video('v-${caption.hashCode}', caption));
      _expectVideoGeometry(tester, width: 390);
    }
  });

  testWidgets('Flow shorts dans Home utilisent FunetHomeVideoPublication',
      (tester) async {
    tester.view.physicalSize = const Size(390, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          backgroundColor: Colors.black,
          body: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: HomeHorizontalVideoCarousel(),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(FunetHomeVideoPublication), findsWidgets);
    final first = find.byType(FunetHomeVideoPublication).first;
    final rect = tester.getRect(first);
    const scale = 390 / FunetHomeVideoGeometry.phoneWidth;
    expect(rect.width, closeTo(390, 0.5));
    expect(
      rect.height,
      closeTo(FunetHomeVideoGeometry.videoHeight * scale, 0.5),
    );

    final media = tester.getRect(
      find.descendant(of: first, matching: find.byType(ClipRRect)).first,
    );
    expect(media.width, closeTo(FunetHomeVideoGeometry.videoWidth * scale, 0.5));
    expect(find.byType(FunetControllableVideo), findsWidgets);
  });

  testWidgets('widget isolé — réactions hors vidéo', (tester) async {
    const width = 390.0;
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: SizedBox(
            width: width,
            child: FunetHomeVideoPublication(
              reactions: [
                ReactionAction(kind: ReactionKind.like, label: '24'),
                ReactionAction(kind: ReactionKind.comment, label: '8'),
                ReactionAction(kind: ReactionKind.share, label: '5'),
              ],
              video: ColoredBox(color: Colors.blue),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    _expectVideoGeometry(tester, width: width);
  });

  test('compteurs vidéo — abréviation FUNET, pas de faux compteur', () {
    expect(funetHomeVideoCountLabel('2400000'), '2,4 M');
    expect(funetHomeVideoCountLabel('25700'), '25,7 K');
    expect(funetHomeVideoCountLabel('125'), '125');
    expect(funetHomeVideoCountLabel('9.2K'), '9.2K');
    expect(funetHomeVideoCountLabel('Partager'), isNull);
    expect(funetHomeVideoCountLabel(''), isNull);
  });

  testWidgets('colonne vidéo — cœur, commentaire, partage, points', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: SizedBox(
            width: 390,
            child: FunetHomeVideoPublication(
              reactions: [
                ReactionAction(kind: ReactionKind.download, label: '1'),
                ReactionAction(kind: ReactionKind.more, label: 'More'),
                ReactionAction(kind: ReactionKind.share, label: '65000'),
                ReactionAction(kind: ReactionKind.comment, label: '25700'),
                ReactionAction(kind: ReactionKind.like, label: '2400000'),
              ],
              video: ColoredBox(color: Colors.blue),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final keys = [
      'home-video-action-like',
      'home-video-action-comment',
      'home-video-action-share',
      'home-video-action-more',
    ];
    expect(find.byKey(const ValueKey('home-video-action-download')), findsNothing);
    var previousBottom = 0.0;
    for (final key in keys) {
      final rect = tester.getRect(find.byKey(ValueKey(key)));
      expect(rect.top, greaterThanOrEqualTo(previousBottom - 0.5));
      expect(rect.width, greaterThanOrEqualTo(48));
      expect(rect.height, greaterThanOrEqualTo(48));
      previousBottom = rect.bottom;
    }

    expect(find.text('2,4 M'), findsOneWidget);
    expect(find.text('25,7 K'), findsOneWidget);
    expect(find.text('65 K'), findsOneWidget);
    expect(find.text('More'), findsNothing);

    expect(
      tester.widget<FunetLikeIcon>(find.byType(FunetLikeIcon)).isActive,
      isFalse,
    );
    await tester.tap(find.byType(LikeReactionButton));
    await tester.pump();
    expect(
      tester.widget<FunetLikeIcon>(find.byType(FunetLikeIcon)).isActive,
      isTrue,
    );
    await tester.tap(find.byType(LikeReactionButton));
    await tester.pump();
    expect(
      tester.widget<FunetLikeIcon>(find.byType(FunetLikeIcon)).isActive,
      isFalse,
    );

    final media = tester.getRect(find.byType(ClipRRect));
    expect(
      media.width,
      closeTo(FunetHomeVideoGeometry.videoWidth * (390 / 8), 0.5),
    );
    expect(tester.takeException(), isNull);
  });
}
