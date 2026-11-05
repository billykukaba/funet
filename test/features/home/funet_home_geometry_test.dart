import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/widgets/reaction_rail.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_geometry.dart';
import 'package:funet/features/home/presentation/widgets/funet_photo_publication_layout.dart';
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

const _shortCaption = 'Street fashion from Lagos at golden hour.';
const _mediumCaption =
    'Une journée magnifique au bord du fleuve avec toute l’équipe, '
    'on prépare déjà la prochaine sortie FUNET.';
const _multipleCaption =
    'Retour sur notre semaine de création avec la communauté FUNET.\n'
    'Plus de détails sur funet.app/blog/semaine-creation\n'
    'La semaine qui a tout changé';

Publication _photo(String id, String caption) => Publication(
      id: id,
      authorName: 'Mila Craft',
      authorAvatar: 'https://example.com/avatar.png',
      type: PublicationType.photo,
      caption: caption,
      mediaUrl: 'https://example.com/photo.png',
      likes: 1200,
      comments: 48,
      shares: 12,
      views: 5400,
    );

Future<void> _pump(WidgetTester tester, Publication post,
    {double width = 390}) async {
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

void _expectCommonGeometry(
  WidgetTester tester, {
  required double width,
  required FunetPhotoLayoutMetrics metrics,
}) {
  final scale = width / FunetHomeGeometry.phoneWidth;
  final heightMeters = metrics.height;

  final geometry = find.byType(FunetSinglePhotoGeometry);
  expect(geometry, findsOneWidget);

  final block = tester.getRect(geometry);
  expect(block.width, closeTo(width, 0.5));
  expect(block.height, closeTo(heightMeters * scale, 0.5));

  final media = tester.getRect(
    find.descendant(of: geometry, matching: find.byType(ClipRRect)),
  );
  expect(media.left, closeTo(metrics.leftSpace * scale, 0.5));
  expect(media.width, closeTo(metrics.contentWidth * scale, 0.5));
  expect(media.height, closeTo(heightMeters * scale, 0.5));
  expect(
    media.width / media.height,
    closeTo(metrics.aspectRatio, 0.01),
  );

  final column = tester.getRect(find.byType(FunetHomeReactionColumn));
  expect(column.width, closeTo(metrics.reactionSpace * scale, 0.5));
  expect(column.height, closeTo(heightMeters * scale, 0.5));
  expect(
    column.left - media.right,
    closeTo(metrics.contentReactionGap * scale, 0.5),
  );
  expect(column.right, closeTo(width, 0.5));

  // Boutons alignés à gauche de la zone → proches du média.
  final firstReaction = tester.getRect(
    find.descendant(
      of: find.byType(FunetHomeReactionColumn),
      matching: find.byType(FunetHomeReaction),
    ).first,
  );
  expect(firstReaction.left, closeTo(column.left, 0.5));

  final clip = tester.widget<ClipRRect>(
    find.descendant(of: geometry, matching: find.byType(ClipRRect)),
  );
  expect(
    clip.borderRadius,
    BorderRadius.circular(metrics.cornerRadius * scale),
  );

  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(() => HttpOverrides.global = _TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  test('photo unique 0,30+6,28+0,14+1,28=8 — une seule forme', () {
    expect(FunetHomeGeometry.validateWidth(), isTrue);
    expect(FunetHomeGeometry.validateGeometry(), isTrue);
    expect(FunetHomeGeometry.shortMetrics.isValid, isTrue);
    expect(FunetHomeGeometry.mediumMetrics.isValid, isTrue);
    expect(
      FunetHomeGeometry.homeLeftMarginLessThanRight(
        FunetHomeGeometry.shortMetrics,
      ),
      isTrue,
    );
    expect(
      FunetHomeGeometry.homeLeftMarginLessThanRight(
        FunetHomeGeometry.mediumMetrics,
      ),
      isTrue,
    );
  });

  test('Découvrir photo unique : centrée, plus large que Home, coins communs',
      () {
    expect(FunetHomeGeometry.validateDiscoverGeometry(), isTrue);
    expect(FunetHomeGeometry.discoverContentWidth, 6.72);
    expect(FunetHomeGeometry.discoverSideSpace, closeTo(0.64, 1e-9));
    expect(
      FunetHomeGeometry.discoverContentWidth,
      greaterThan(FunetHomeGeometry.mediumContentWidth),
    );
    expect(
      FunetHomeGeometry.discoverContentWidth,
      greaterThan(FunetHomeGeometry.contentWidth),
    );
    expect(
      FunetHomeGeometry.discoverPhotoCornerRadius,
      closeTo(FunetHomeGeometry.discoverContentWidth * 0.05, 1e-9),
    );
    expect(
      FunetHomeGeometry.photoCornerRadius,
      closeTo(FunetHomeGeometry.contentWidth * 0.05, 1e-9),
    );
    expect(
      FunetHomeGeometry.discoverPhotoAspectRatio,
      FunetHomeGeometry.referencePhotoAspectRatio,
    );
  });

  test('photo unique : hauteur = contentWidth / 0,8 (ratio 1,25)', () {
    final expected = FunetHomeGeometry.photoPublicationHeight;
    expect(funetPhotoPublicationHeight(FunetPhotoDescriptionType.short),
        expected);
    expect(funetPhotoPublicationHeight(FunetPhotoDescriptionType.multiple),
        expected);
    expect(
      FunetHomeGeometry.contentWidth /
          FunetHomeGeometry.referencePhotoAspectRatio,
      closeTo(expected, 0.000001),
    );
    expect(
      FunetHomeGeometry.contentWidth / expected,
      closeTo(FunetHomeGeometry.referencePhotoAspectRatio, 0.000001),
    );
  });

  test('photo moyenne : même cadre que la forme unique', () {
    const ratio = FunetHomeGeometry.referencePhotoAspectRatio;
    expect(FunetHomeGeometry.mediumPhotoAspectRatio, ratio);
    expect(FunetHomeGeometry.mediumContentWidth, 6.28);
    expect(FunetHomeGeometry.mediumLeftSpace, 0.30);
    expect(FunetHomeGeometry.mediumContentReactionGap, 0.14);
    expect(FunetHomeGeometry.mediumReactionSpace, 1.28);
    expect(
      FunetHomeGeometry.mediumPhotoCornerRadius,
      FunetHomeGeometry.photoCornerRadius,
    );

    final height = FunetHomeGeometry.mediumPhotoPublicationHeight;
    expect(height, closeTo(6.28 / 0.8, 0.001));
    expect(
      FunetHomeGeometry.mediumContentWidth / ratio,
      closeTo(height, 0.000001),
    );
    expect(
      FunetHomeGeometry.mediumContentWidth / height,
      closeTo(ratio, 0.000001),
    );
    expect(
      funetPhotoPublicationHeight(FunetPhotoDescriptionType.medium),
      height,
    );
    // Ne pas dériver depuis left+photo.
    expect(
      height,
      isNot(
        closeTo(
          (FunetHomeGeometry.mediumLeftSpace +
                  FunetHomeGeometry.mediumContentWidth) /
              ratio,
          0.01,
        ),
      ),
    );
  });

  test('classification → types géométrie', () {
    expect(funetPhotoDescriptionLengthFor(_shortCaption),
        FunetPhotoDescriptionLength.short);
    expect(funetPhotoDescriptionLengthFor(_mediumCaption),
        FunetPhotoDescriptionLength.medium);
    expect(funetPhotoDescriptionLengthFor(_multipleCaption),
        FunetPhotoDescriptionLength.long);
  });

  testWidgets('Forme 1 courte : même cadre standard',
      (tester) async {
    await _pump(tester, _photo('f1', _shortCaption));
    _expectCommonGeometry(
      tester,
      width: 390,
      metrics: FunetHomeGeometry.shortMetrics,
    );
    expect(
      tester.widget<FunetSinglePhotoGeometry>(
        find.byType(FunetSinglePhotoGeometry),
      ).type,
      FunetPhotoDescriptionType.short,
    );
  });

  testWidgets('Forme 2 moyenne : même cadre standard',
      (tester) async {
    await _pump(tester, _photo('f2', _mediumCaption));
    _expectCommonGeometry(
      tester,
      width: 390,
      metrics: FunetHomeGeometry.mediumMetrics,
    );
    expect(
      tester.widget<FunetSinglePhotoGeometry>(
        find.byType(FunetSinglePhotoGeometry),
      ).type,
      FunetPhotoDescriptionType.medium,
    );
  });

  testWidgets('Forme 3 légende longue : même cadre standard', (tester) async {
    await _pump(tester, _photo('f3', _multipleCaption));
    _expectCommonGeometry(
      tester,
      width: 390,
      metrics: FunetHomeGeometry.shortMetrics,
    );
    expect(
      tester.widget<FunetSinglePhotoGeometry>(
        find.byType(FunetSinglePhotoGeometry),
      ).type,
      FunetPhotoDescriptionType.multiple,
    );
  });

  testWidgets('courte = moyenne = légende longue', (tester) async {
    await _pump(tester, _photo('w-short', _shortCaption));
    final shortMedia = tester
        .getRect(
          find.descendant(
            of: find.byType(FunetSinglePhotoGeometry),
            matching: find.byType(ClipRRect),
          ),
        )
        .width;
    final shortCol =
        tester.getRect(find.byType(FunetHomeReactionColumn)).width;

    await _pump(tester, _photo('w-med', _mediumCaption));
    final medMedia = tester
        .getRect(
          find.descendant(
            of: find.byType(FunetSinglePhotoGeometry),
            matching: find.byType(ClipRRect),
          ),
        )
        .width;
    final medCol = tester.getRect(find.byType(FunetHomeReactionColumn)).width;

    await _pump(tester, _photo('w-mult', _multipleCaption));
    final multMedia = tester
        .getRect(
          find.descendant(
            of: find.byType(FunetSinglePhotoGeometry),
            matching: find.byType(ClipRRect),
          ),
        )
        .width;

    expect(shortMedia, closeTo(FunetHomeGeometry.contentWidth * (390 / 8), 0.5));
    expect(medMedia,
        closeTo(FunetHomeGeometry.mediumContentWidth * (390 / 8), 0.5));
    expect(shortMedia, closeTo(medMedia, 0.5));
    expect(shortCol, closeTo(FunetHomeGeometry.reactionSpace * (390 / 8), 0.5));
    expect(medCol,
        closeTo(FunetHomeGeometry.mediumReactionSpace * (390 / 8), 0.5));
    expect(multMedia, closeTo(shortMedia, 0.5));
  });

  testWidgets('réactions PHOTO : diamètre / gap recalibrés', (tester) async {
    const width = 390.0;
    const scale = width / FunetHomeGeometry.phoneWidth;
    await _pump(tester, _photo('rx', _shortCaption), width: width);

    final items = find.descendant(
      of: find.byType(FunetHomeReactionColumn),
      matching: find.byType(FunetHomeReaction),
    );
    expect(tester.widgetList(items).length, greaterThanOrEqualTo(3));
    expect(
      tester.getSize(items.first).width,
      closeTo(FunetHomeGeometry.photoReactionItemWidth * scale, 1),
    );
    final count = tester.widgetList(items).length;
    for (var i = 0; i < count - 1; i++) {
      final gap =
          tester.getRect(items.at(i + 1)).top - tester.getRect(items.at(i)).bottom;
      expect(
        gap,
        closeTo(FunetHomeGeometry.photoReactionVerticalGap * scale, 1.5),
      );
    }
  });

  test('publication photo : une seule proportion', () {
    expect(FunetHomeGeometry.contentWidth, 6.28);
    expect(FunetHomeGeometry.leftSpace, 0.30);
    expect(FunetHomeGeometry.reactionSpace, 1.28);
    expect(FunetHomeGeometry.contentReactionGap, 0.14);
    expect(FunetHomeGeometry.photoHeightOverWidth, 1.25);
    expect(FunetHomeGeometry.referencePhotoAspectRatio, 0.8);
    expect(
      FunetHomeGeometry.shortDescriptionHeight,
      FunetHomeGeometry.photoPublicationHeight,
    );
    expect(
      FunetHomeGeometry.longDescriptionHeight,
      FunetHomeGeometry.photoPublicationHeight,
    );
    expect(FunetHomeGeometry.validateGeometry(), isTrue);
  });

  testWidgets('responsive 320 / 390 / 800 — même ratio',
      (tester) async {
    for (final width in [320.0, 390.0, 800.0]) {
      await _pump(tester, _photo('rm-$width', _mediumCaption), width: width);
      _expectCommonGeometry(
        tester,
        width: width,
        metrics: FunetHomeGeometry.mediumMetrics,
      );
    }
  });

  testWidgets('callback réaction après animation', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: FunetHomeReactionColumn.fromActions(
              [
                ReactionAction(
                  kind: ReactionKind.like,
                  label: '12',
                  onTap: () => taps++,
                ),
              ],
              scale: 48.75,
              publicationHeightMeters: 8,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(FunetHomeReaction));
    await tester.pump();
    // Callback immédiat (feedback parallèle) — comportement actuel.
    expect(taps, 1);
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  for (final width in [320.0, 390.0, 800.0]) {
    testWidgets('pas d’overflow ni recouvrement à ${width.toInt()} px',
        (tester) async {
      for (final caption in [_shortCaption, _mediumCaption, _multipleCaption]) {
        await _pump(tester, _photo('ov-$width-${caption.length}', caption),
            width: width);
        expect(tester.takeException(), isNull);
        final media = tester.getRect(
          find.descendant(
            of: find.byType(FunetSinglePhotoGeometry),
            matching: find.byType(ClipRRect),
          ),
        );
        final column = tester.getRect(find.byType(FunetHomeReactionColumn));
        expect(column.left, greaterThan(media.right - 0.5));
      }
    });
  }
}
