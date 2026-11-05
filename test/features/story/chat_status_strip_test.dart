import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/data/story_mock_data.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/story/presentation/story_viewer_page.dart';
import 'package:funet/features/story/presentation/widgets/funet_status_strip.dart';

/// 1×1 PNG transparent — évite les appels réseau picsum en tests.
const _kTinyPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

class _MockHttpClient implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockRequest implements HttpClientRequest {
  @override
  HttpHeaders get headers => _MockHeaders();

  @override
  Future<HttpClientResponse> close() async => _MockResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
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
  int get contentLength => _bytes.length;

  static final _bytes = Uri.parse(
    'data:image/png;base64,$_kTinyPngBase64',
  ).data!.contentAsBytes();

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
    return Stream<List<int>>.fromIterable([_bytes]).listen(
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

void main() {
  setUpAll(() {
    HttpOverrides.global = _TestHttpOverrides();
  });

  tearDownAll(() {
    HttpOverrides.global = null;
  });

  String _author(CommonFinders find) {
    final texts = find
        .descendant(
          of: find.byType(StoryViewerPage),
          matching: find.byWidgetPredicate(
            (w) =>
                w is Text &&
                w.style?.fontWeight == FontWeight.w700 &&
                w.maxLines == 1,
          ),
        )
        .evaluate()
        .map((e) => (e.widget as Text).data)
        .whereType<String>()
        .toList();
    expect(texts, isNotEmpty);
    return texts.first;
  }

  Future<void> _swipeStories(WidgetTester tester, Offset offset) async {
    // Swipe au centre (zone IgnorePointer → PageView).
    final center = tester.getCenter(find.byType(StoryViewerPage));
    final gesture = await tester.startGesture(center);
    await gesture.moveBy(offset);
    await gesture.up();
    await tester.pumpAndSettle();
  }

  group('FunetStatusStrip — noms', () {
    testWidgets('affiche la rangée sans overflow de layout', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FunetStatusStrip(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Statuts'), findsOneWidget);
      expect(find.text('Votre statut'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('noms longs restent bornés (ellipsis, largeur contrôlée)',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FunetStatusStrip(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.takeException(), isNull);

      final texts = tester.widgetList<Text>(find.byType(Text));
      final statusLabels = texts.where(
        (t) =>
            t.maxLines == 1 &&
            t.overflow == TextOverflow.ellipsis &&
            t.textAlign == TextAlign.center,
      );
      expect(statusLabels, isNotEmpty);
    });

    testWidgets('scroll horizontal de la rangée conserve plusieurs items',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: FunetStatusStrip()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(ListView), findsWidgets);
      await tester.drag(find.byType(ListView).first, const Offset(-200, 0));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('Status strip ↔ viewer data', () {
    test('storiesForUsers aligne ordre et longueur avec statusUsers', () {
      final users = FunetStatusStrip.statusUsers();
      final stories = FunetStatusStrip.storiesForUsers(users);
      expect(stories.length, users.length);
      expect(stories, isNotEmpty);
      expect(stories.first.author, 'Vous');
      if (users.length > 1) {
        expect(stories[1].author, users[1].displayName);
      }
    });

    test('index milieu cohérent pour ouverture', () {
      final users = FunetStatusStrip.statusUsers();
      final stories = FunetStatusStrip.storiesForUsers(users);
      final mid = (users.length / 2).floor().clamp(0, stories.length - 1);
      expect(stories[mid].id, 'status-${users[mid].id}');
    });
  });

  group('StoryViewerPage — navigation', () {
    final stories = List<StoryItem>.generate(
      4,
      (i) => StoryItem(
        id: 's$i',
        author: ['SkyRift', 'Neville', 'OceanRae', 'Aiko Vibe'][i],
        avatarUrl: 'https://example.com/a$i.png',
        imageUrl: 'https://example.com/s$i.png',
        caption: 'cap $i',
      ),
    );

    testWidgets('ouvre sur initialIndex milieu', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: StoryViewerPage(stories: stories, initialIndex: 2),
        ),
      );
      await tester.pump();

      expect(_author(find), 'OceanRae');
      expect(find.byType(PageView), findsOneWidget);
    });

    testWidgets('swipe gauche → statut suivant', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: StoryViewerPage(stories: stories, initialIndex: 1),
        ),
      );
      await tester.pumpAndSettle();
      expect(_author(find), 'Neville');

      await _swipeStories(tester, const Offset(-500, 0));
      expect(_author(find), 'OceanRae');
    });

    testWidgets('swipe droite → statut précédent', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: StoryViewerPage(stories: stories, initialIndex: 2),
        ),
      );
      await tester.pumpAndSettle();

      await _swipeStories(tester, const Offset(500, 0));
      expect(_author(find), 'Neville');
    });

    testWidgets('dernier statut : swipe suivant ne crash pas', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: StoryViewerPage(stories: stories, initialIndex: 3),
        ),
      );
      await tester.pumpAndSettle();
      expect(_author(find), 'Aiko Vibe');

      await _swipeStories(tester, const Offset(-500, 0));
      expect(_author(find), 'Aiko Vibe');
      expect(tester.takeException(), isNull);
    });

    testWidgets('premier statut : swipe précédent ne crash pas',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: StoryViewerPage(stories: stories, initialIndex: 0),
        ),
      );
      await tester.pumpAndSettle();

      await _swipeStories(tester, const Offset(500, 0));
      expect(_author(find), 'SkyRift');
      expect(tester.takeException(), isNull);
    });

    testWidgets('bouton retour ferme le lecteur', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => StoryViewerPage.open(
                  context,
                  stories: stories,
                  initialIndex: 0,
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(StoryViewerPage), findsOneWidget);

      await tester.tap(find.byIcon(FunetSymbols.close));
      await tester.pumpAndSettle();
      expect(find.byType(StoryViewerPage), findsNothing);
      expect(find.text('open'), findsOneWidget);
    });
  });
}
