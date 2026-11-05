import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/data/story_mock_data.dart';
import 'package:funet/core/story/status_state_repository.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/story/presentation/story_viewer_page.dart';
import 'package:funet/features/story/presentation/widgets/funet_status_strip.dart';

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

  /// Quatre Statuts Chat (ordre strip hors « Votre statut »).
  final chatFour = List<StoryItem>.generate(
    4,
    (i) => StoryItem(
      id: 'chat-$i',
      author: ['SkyRift', 'Neville', 'OceanRae', 'Aiko Vibe'][i],
      avatarUrl: 'https://example.com/a$i.png',
      imageUrl: 'https://example.com/s$i.png',
      caption: 'Status FUNET · ${['SkyRift', 'Neville', 'OceanRae', 'Aiko Vibe'][i]}',
    ),
  );

  String authorOf(WidgetTester tester) {
    final text = tester.widget<Text>(
      find.byKey(const ValueKey('status-viewer-author')),
    );
    return text.data ?? '';
  }

  Future<void> swipe(WidgetTester tester, Offset delta) async {
    await tester.drag(find.byType(PageView), delta);
    await tester.pumpAndSettle();
  }

  Future<void> openAt(WidgetTester tester, int index) async {
    await tester.pumpWidget(
      MaterialApp(
        home: StoryViewerPage(stories: chatFour, initialIndex: index),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Étape 2 — Lecteur plein écran + navigation', () {
    testWidgets('TEST 1 — toucher SkyRift ouvre SkyRift', (tester) async {
      await openAt(tester, 0);
      expect(authorOf(tester), 'SkyRift');
      expect(find.byType(PageView), findsOneWidget);
    });

    testWidgets('TEST 2 — SkyRift swipe gauche → Neville', (tester) async {
      await openAt(tester, 0);
      await swipe(tester, const Offset(-500, 0));
      expect(authorOf(tester), 'Neville');
    });

    testWidgets('TEST 3 — Neville swipe gauche → OceanRae', (tester) async {
      await openAt(tester, 1);
      await swipe(tester, const Offset(-500, 0));
      expect(authorOf(tester), 'OceanRae');
    });

    testWidgets('TEST 4 — OceanRae swipe gauche → Aiko Vibe', (tester) async {
      await openAt(tester, 2);
      await swipe(tester, const Offset(-500, 0));
      expect(authorOf(tester), 'Aiko Vibe');
    });

    testWidgets('TEST 5 — Aiko Vibe swipe droite → OceanRae', (tester) async {
      await openAt(tester, 3);
      await swipe(tester, const Offset(500, 0));
      expect(authorOf(tester), 'OceanRae');
    });

    testWidgets('TEST 6 — OceanRae swipe droite → Neville', (tester) async {
      await openAt(tester, 2);
      await swipe(tester, const Offset(500, 0));
      expect(authorOf(tester), 'Neville');
    });

    testWidgets('TEST 7 — ouverture directe OceanRae', (tester) async {
      await openAt(tester, 2);
      expect(authorOf(tester), 'OceanRae');
    });

    testWidgets('TEST 8 — ouverture directe Aiko Vibe', (tester) async {
      await openAt(tester, 3);
      expect(authorOf(tester), 'Aiko Vibe');
    });

    testWidgets('TEST 9 — bouton retour → Chat', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => StoryViewerPage.open(
                  context,
                  stories: chatFour,
                  initialIndex: 1,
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
      expect(authorOf(tester), 'Neville');

      await tester.tap(find.byIcon(FunetSymbols.arrowBack));
      await tester.pumpAndSettle();
      expect(find.byType(StoryViewerPage), findsNothing);
      expect(find.text('open'), findsOneWidget);
    });

    testWidgets('TEST 10 — premier + swipe droite sans crash', (tester) async {
      await openAt(tester, 0);
      await swipe(tester, const Offset(500, 0));
      expect(authorOf(tester), 'SkyRift');
      expect(tester.takeException(), isNull);
    });

    testWidgets('TEST 11 — dernier + swipe gauche sans crash', (tester) async {
      await openAt(tester, 3);
      await swipe(tester, const Offset(-500, 0));
      expect(authorOf(tester), 'Aiko Vibe');
      expect(tester.takeException(), isNull);
    });

    testWidgets('liste vide : open ne pousse pas de route', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => StoryViewerPage.open(
                  context,
                  stories: const [],
                  initialIndex: 0,
                ),
                child: const Text('open-empty'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open-empty'));
      await tester.pumpAndSettle();
      expect(find.byType(StoryViewerPage), findsNothing);
    });

    test('index Chat réel : SkyRift…Aiko alignés sur la rangée', () {
      final users = FunetStatusStrip.statusUsers();
      expect(users, isNotEmpty);
      final stories = StatusStateRepository.instance.stories;
      // Rangée = Vous + conversations Chat.
      expect(stories.first.author, 'Vous');
      final names = stories.map((s) => s.author).toList();
      expect(names, containsAll(['SkyRift', 'Neville', 'OceanRae', 'Aiko Vibe']));
      final ocean = stories.indexWhere((s) => s.author == 'OceanRae');
      expect(ocean, greaterThan(0));
      expect(stories[ocean].id, 'status-c2');
    });
  });
}
