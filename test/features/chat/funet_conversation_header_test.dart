import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/social/relationship_models.dart';
import 'package:funet/core/widgets/funet_flow_bubble.dart';
import 'package:funet/core/widgets/funet_profile_ring.dart';
import 'package:funet/features/chat/presentation/conversation_page.dart';
import 'package:funet/features/chat/presentation/widgets/funet_conversation_header.dart';
import 'package:funet/features/chat/theme/funet_conversation_themes.dart';
import 'package:funet/features/fusion/presentation/fusion_call_page.dart';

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

Future<void> _pumpHeader(
  WidgetTester tester, {
  required ScrollController scroll,
  Size size = const Size(390, 844),
  VoidCallback? onBack,
  VoidCallback? onVideo,
  VoidCallback? onAudio,
  VoidCallback? onTheme,
  VoidCallback? onSearch,
  VoidCallback? onBlock,
  VoidCallback? onReport,
  VoidCallback? onDelete,
  VoidCallback? onProfile,
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: Scaffold(
          body: Stack(
            children: [
              ListView.builder(
                controller: scroll,
                padding: const EdgeInsets.only(
                  top: FunetConversationHeader.expandedHeight,
                ),
                itemCount: 40,
                itemBuilder: (_, i) => SizedBox(
                  height: 80,
                  child: Text('msg-$i'),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: FunetConversationHeader(
                  scrollController: scroll,
                  avatar: MemoryImage(_png),
                  name: 'SkyRift',
                  subtitle: 'en ligne',
                  isOnline: true,
                  onBack: onBack,
                  onVideoCall: onVideo,
                  onAudioCall: onAudio,
                  onChangeTheme: onTheme,
                  onSearch: onSearch,
                  onBlock: onBlock,
                  onReport: onReport,
                  onDeleteConversation: onDelete,
                  onProfile: onProfile,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  // Place au bas (messages récents).
  if (scroll.hasClients) {
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  setUpAll(() => HttpOverrides.global = _TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  group('FunetConversationHeader', () {
    late ScrollController scroll;

    setUp(() => scroll = ScrollController());
    tearDown(() => scroll.dispose());

    testWidgets('1/2/3 — ouverture : profil central + nom sous profil',
        (tester) async {
      await _pumpHeader(tester, scroll: scroll);
      expect(find.byType(FunetConversationHeader), findsOneWidget);
      expect(find.byType(FunetProfileRing), findsOneWidget);
      expect(find.text('SkyRift'), findsWidgets);

      final header = tester.getSize(find.byType(FunetConversationHeader));
      expect(header.height, closeTo(FunetConversationHeader.expandedHeight, 2));

      final ringCenter = tester.getCenter(find.byType(FunetProfileRing));
      final screenW = tester.getSize(find.byType(Scaffold)).width;
      expect(ringCenter.dx, closeTo(screenW / 2, 30));
    });

    testWidgets('verre dépoli localisé sous l’en-tête', (tester) async {
      await _pumpHeader(tester, scroll: scroll);
      expect(
        find.descendant(
          of: find.byType(FunetConversationHeader),
          matching: find.byType(BackdropFilter),
        ),
        findsOneWidget,
      );
      // Profil et commandes restent au-dessus du verre.
      expect(find.byType(FunetProfileRing), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);
      expect(find.byIcon(Icons.more_horiz_rounded), findsOneWidget);
    });

    testWidgets('4 — bouton retour capsule', (tester) async {
      var back = 0;
      await _pumpHeader(tester, scroll: scroll, onBack: () => back++);
      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      expect(back, 1);
      final btn = tester.getSize(find.byIcon(Icons.chevron_left_rounded));
      expect(btn.width, lessThanOrEqualTo(42));
    });

    testWidgets('5/6 — bouton paramètres ouvre le menu', (tester) async {
      await _pumpHeader(tester, scroll: scroll, onVideo: () {});
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(FunetConversationSettingsSheet), findsOneWidget);
      expect(find.text('Appel vidéo'), findsOneWidget);
    });

    testWidgets('7/8 — appel vidéo et audio depuis le menu', (tester) async {
      var video = 0;
      var audio = 0;
      await _pumpHeader(
        tester,
        scroll: scroll,
        onVideo: () => video++,
        onAudio: () => audio++,
      );
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Appel vidéo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(video, 1);

      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Appel audio'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(audio, 1);
    });

    testWidgets('10 — modifier le thème', (tester) async {
      var theme = 0;
      await _pumpHeader(tester, scroll: scroll, onTheme: () => theme++);
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Modifier le thème'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(theme, 1);
    });

    testWidgets('11/12/13 — bloquer, signaler, supprimer', (tester) async {
      var block = 0;
      var report = 0;
      var del = 0;
      await _pumpHeader(
        tester,
        scroll: scroll,
        onBlock: () => block++,
        onReport: () => report++,
        onDelete: () => del++,
      );
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Bloquer'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(block, 1);

      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Signaler'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(report, 1);

      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Supprimer la discussion'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(del, 1);
    });

    testWidgets(
        '14/15/16/17 — scroll anciens : réduction + gauche + nom à côté',
        (tester) async {
      await _pumpHeader(tester, scroll: scroll);
      final expandedH =
          tester.getSize(find.byType(FunetConversationHeader)).height;
      final expandedX = tester.getCenter(find.byType(FunetProfileRing)).dx;

      // Remonter vers les anciens messages.
      scroll.jumpTo(0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final compactH =
          tester.getSize(find.byType(FunetConversationHeader)).height;
      final compactX = tester.getCenter(find.byType(FunetProfileRing)).dx;

      expect(compactH, lessThan(expandedH));
      expect(compactX, lessThan(expandedX));
      expect(compactH, closeTo(72, 4));
    });

    testWidgets('20/21 — retour récents : profil re-centre et grandit',
        (tester) async {
      await _pumpHeader(tester, scroll: scroll);
      scroll.jumpTo(0);
      await tester.pump();
      final compactX = tester.getCenter(find.byType(FunetProfileRing)).dx;

      scroll.jumpTo(scroll.position.maxScrollExtent);
      await tester.pump();
      final expandedX = tester.getCenter(find.byType(FunetProfileRing)).dx;
      final expandedH =
          tester.getSize(find.byType(FunetConversationHeader)).height;

      expect(expandedX, greaterThan(compactX));
      expect(expandedH, closeTo(FunetConversationHeader.expandedHeight, 2));
    });

    testWidgets('22/23/24 — petit / grand écran sans overflow', (tester) async {
      for (final w in [320.0, 1400.0]) {
        await _pumpHeader(tester, scroll: scroll, size: Size(w, 800));
        expect(tester.takeException(), isNull);
        expect(find.byType(FunetConversationHeader), findsOneWidget);
      }
    });

    testWidgets('messages éphémères absents si callback null', (tester) async {
      await _pumpHeader(tester, scroll: scroll, onVideo: () {});
      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Messages éphémères'), findsNothing);
    });
  });

  group('ConversationPage — intégration', () {
    testWidgets('header remplace l’ancienne barre + bulles intactes',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final user = ChatMockData.conversations.first.user;
      await tester.pumpWidget(
        MaterialApp(home: ConversationPage(user: user)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(FunetConversationHeader), findsOneWidget);
      expect(find.byType(FunetFlowBubble), findsWidgets);
      expect(find.byIcon(Icons.videocam), findsNothing);
      expect(find.byIcon(Icons.more_horiz_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('menu → appel vidéo ouvre FusionCallPage', (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final user = ChatMockData.conversations.first.user;
      await tester.pumpWidget(
        MaterialApp(home: ConversationPage(user: user)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Appel vidéo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(FusionCallPage), findsOneWidget);
    });

    testWidgets('menu → thème ouvre FunetConversationThemeSelector',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final user = ChatMockData.conversations.first.user;
      await tester.pumpWidget(
        MaterialApp(home: ConversationPage(user: user)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Modifier le thème'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(FunetConversationThemeSelector), findsOneWidget);
      expect(find.text('Gris'), findsOneWidget);
    });

    testWidgets('bloquer avec confirmation utilise RelationshipRepository',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final user = ChatMockData.conversations.first.user;
      await tester.pumpWidget(
        MaterialApp(home: ConversationPage(user: user)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.byIcon(Icons.more_horiz_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Bloquer'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Bloquer'), findsWidgets);
      await tester.tap(find.widgetWithText(TextButton, 'Bloquer'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final rel = LocalRelationshipRepository.instance.get(
        MockData.currentUser.id,
        user.id,
      );
      expect(rel.isBlocked, isTrue);
    });

    testWidgets('fade viewport présent autour des bulles', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final user = ChatMockData.conversations.first.user;
      await tester.pumpWidget(
        MaterialApp(home: ConversationPage(user: user)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FunetConversationMessageFade), findsWidgets);
      expect(find.byType(FunetFlowBubble), findsWidgets);
    });

    testWidgets('header en overlay + verre dépoli sur la page', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final user = ChatMockData.conversations.first.user;
      await tester.pumpWidget(
        MaterialApp(home: ConversationPage(user: user)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(FunetConversationHeader), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(FunetConversationHeader),
          matching: find.byType(BackdropFilter),
        ),
        findsOneWidget,
      );
      expect(find.byType(FunetFlowBubble), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('funetPreserveScrollAfterPrepend', () {
    testWidgets('compense le delta d’extent après prepend', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = ScrollController();
      addTearDown(controller.dispose);
      final items = ValueNotifier<List<double>>([
        for (var i = 0; i < 16; i++) 80.0,
      ]);
      addTearDown(items.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ValueListenableBuilder<List<double>>(
              valueListenable: items,
              builder: (context, heights, _) {
                return ListView.builder(
                  controller: controller,
                  itemCount: heights.length,
                  itemBuilder: (_, i) => SizedBox(
                    height: heights[i],
                    child: Text('row-$i'),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(controller.position.maxScrollExtent, greaterThan(400));
      controller.jumpTo(400);
      await tester.pumpAndSettle();

      final beforeMax = controller.position.maxScrollExtent;
      final beforePixels = controller.position.pixels;

      items.value = [200.0, ...items.value];
      await tester.pumpAndSettle();

      final growth = controller.position.maxScrollExtent - beforeMax;
      expect(growth, greaterThan(0));

      // Si Flutter a déjà compensé, le helper reste idempotent.
      funetPreserveScrollAfterPrepend(
        controller,
        previousMaxExtent: beforeMax,
        previousPixels: beforePixels,
      );
      await tester.pump();

      expect(
        controller.position.pixels,
        closeTo(beforePixels + growth, 2),
      );
    });
  });
}
