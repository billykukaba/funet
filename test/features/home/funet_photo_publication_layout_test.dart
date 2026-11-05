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

const _shortCaption = 'Coucher de soleil sur le fleuve.';
const _mediumCaption =
    'Une journée magnifique au bord du fleuve avec toute l’équipe, '
    'on prépare déjà la prochaine sortie FUNET.';
const _longCaption =
    'Retour sur notre semaine de création avec la communauté FUNET.\n'
    'Plus de détails sur funet.app/blog/semaine-creation\n'
    'La semaine qui a tout changé';

Publication _photo(String id, String caption) => Publication(
      id: id,
      authorName: 'Amani Test',
      authorAvatar: 'https://example.com/avatar.png',
      type: PublicationType.photo,
      caption: caption,
      mediaUrl: 'https://example.com/photo.png',
      likes: 1200,
      comments: 48,
      shares: 12,
      views: 5400,
    );

Future<void> _pumpCard(
  WidgetTester tester,
  Publication post, {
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

void main() {
  setUpAll(() => HttpOverrides.global = _TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  group('Classification des descriptions', () {
    test('courte / moyenne / longue', () {
      expect(funetPhotoDescriptionLengthFor(_shortCaption),
          FunetPhotoDescriptionLength.short);
      expect(funetPhotoDescriptionLengthFor(_mediumCaption),
          FunetPhotoDescriptionLength.medium);
      expect(funetPhotoDescriptionLengthFor(_longCaption),
          FunetPhotoDescriptionLength.long);
    });
  });

  group('Trois formes — géométrie commune FunetSinglePhotoGeometry', () {
    testWidgets('A courte → short · hauteur ratio X', (tester) async {
      await _pumpCard(tester, _photo('a', _shortCaption));
      final g = tester.widget<FunetSinglePhotoGeometry>(
        find.byType(FunetSinglePhotoGeometry),
      );
      expect(g.type, FunetPhotoDescriptionType.short);
      expect(
        tester.getRect(find.byType(FunetSinglePhotoGeometry)).height,
        closeTo(
          FunetHomeGeometry.photoPublicationHeight * (390 / 8),
          0.5,
        ),
      );
    });

    testWidgets('B moyenne → medium · hauteur ratio 336/419', (tester) async {
      await _pumpCard(tester, _photo('b', _mediumCaption));
      final g = tester.widget<FunetSinglePhotoGeometry>(
        find.byType(FunetSinglePhotoGeometry),
      );
      expect(g.type, FunetPhotoDescriptionType.medium);
      expect(
        tester.getRect(find.byType(FunetSinglePhotoGeometry)).height,
        closeTo(
          FunetHomeGeometry.mediumPhotoPublicationHeight * (390 / 8),
          0.5,
        ),
      );
      final media = tester.getRect(
        find.descendant(
          of: find.byType(FunetSinglePhotoGeometry),
          matching: find.byType(ClipRRect),
        ),
      );
      expect(
        media.width / media.height,
        closeTo(FunetHomeGeometry.referencePhotoAspectRatio, 0.01),
      );
      expect(
        media.width,
        closeTo(FunetHomeGeometry.mediumContentWidth * (390 / 8), 0.5),
      );
    });

    testWidgets('C multiple → multiple · même hauteur X', (tester) async {
      await _pumpCard(tester, _photo('c', _longCaption));
      final g = tester.widget<FunetSinglePhotoGeometry>(
        find.byType(FunetSinglePhotoGeometry),
      );
      expect(g.type, FunetPhotoDescriptionType.multiple);
      expect(
        tester.getRect(find.byType(FunetSinglePhotoGeometry)).height,
        closeTo(
          FunetHomeGeometry.photoPublicationHeight * (390 / 8),
          0.5,
        ),
      );
    });

    testWidgets('A : deux lignes · B : quatre · C : texte riche', (tester) async {
      await _pumpCard(tester, _photo('test-a', _shortCaption));
      expect(tester.widget<Text>(find.text(_shortCaption)).maxLines, 2);

      await _pumpCard(tester, _photo('test-b', _mediumCaption));
      expect(tester.widget<Text>(find.text(_mediumCaption)).maxLines, 4);

      await _pumpCard(tester, _photo('test-c', _longCaption));
      expect(find.text(_longCaption), findsNothing);
      expect(
        find.textContaining('La semaine qui a tout changé', findRichText: true),
        findsWidgets,
      );
    });

    testWidgets('description au-dessus · réactions à droite · pas de recouvrement',
        (tester) async {
      for (final caption in [_shortCaption, _mediumCaption, _longCaption]) {
        await _pumpCard(tester, _photo('d-${caption.length}', caption));
        final media = tester.getRect(
          find.descendant(
            of: find.byType(FunetSinglePhotoGeometry),
            matching: find.byType(ClipRRect),
          ),
        );
        final column = tester.getRect(find.byType(FunetHomeReactionColumn));
        expect(column.left, greaterThanOrEqualTo(media.right - 0.5));
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('Fonctionnalités conservées', () {
    testWidgets('callback de réaction (colonne géométrique)', (tester) async {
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
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('les autres types ne passent pas par la géométrie photo',
        (tester) async {
      await _pumpCard(
        tester,
        const Publication(
          id: 'fu-1',
          authorName: 'Amani Test',
          authorAvatar: 'https://example.com/avatar.png',
          type: PublicationType.fuText,
          caption: 'Un FuTexte',
          mediaUrl: '',
          likes: 1,
          comments: 1,
          shares: 1,
          views: 1,
        ),
      );
      expect(find.byType(FunetSinglePhotoGeometry), findsNothing);

      await _pumpCard(tester, _photo('p5', 'Galerie Fusion'));
      expect(find.byType(FunetSinglePhotoGeometry), findsNothing);
    });
  });
}
