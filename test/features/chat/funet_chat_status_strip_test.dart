import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/story/status_state_repository.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_profile_ring.dart';
import 'package:funet/features/chat/presentation/widgets/funet_chat_status_strip.dart';
import 'package:funet/features/publish/models/publish_type.dart';
import 'package:funet/features/publish/presentation/publish_create_page.dart';
import 'package:funet/features/story/presentation/story_viewer_page.dart';
import 'package:funet/features/story/presentation/widgets/funet_status_strip.dart';
import 'package:funet/omni/agents/chat/chat_status_counter.dart';

/// 1×1 PNG — aucun appel réseau en test.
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

FunetChatStatusItem _item(
  String id,
  String name, {
  bool mine = false,
  bool online = false,
  bool hasStatus = true,
  bool unread = false,
}) =>
    FunetChatStatusItem(
      id: id,
      name: name,
      avatar: MemoryImage(_png),
      isYourStatus: mine,
      isOnline: online,
      hasStatus: hasStatus,
      hasUnreadStatus: unread,
    );

FunetProfileRing _ringOf(WidgetTester tester, String name) {
  final item = find.ancestor(
    of: find.text(name),
    matching: find.byType(Column),
  );
  return tester.widget<FunetProfileRing>(
    find.descendant(
      of: item.first,
      matching: find.byType(FunetProfileRing),
    ).first,
  );
}

/// Rendu RGBA d'un anneau seul (82 × 82 = avatar 72 + 2 × (3 + 2)).
Future<ByteData> _renderRing(
  WidgetTester tester, {
  bool hasStatus = true,
  bool unread = false,
}) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    Center(
      child: RepaintBoundary(
        key: key,
        child: CustomPaint(
          size: const Size(82, 82),
          painter: FunetStatusRingPainter(
            strokeWidth: 3,
            hasStatus: hasStatus,
            hasUnreadStatus: unread,
          ),
        ),
      ),
    ),
  );
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final data = await tester.runAsync(() async {
    final image = await boundary.toImage();
    return image.toByteData(format: ui.ImageByteFormat.rawRgba);
  });
  return data!;
}

List<int> _px(ByteData data, int x, int y) {
  final o = (y * 82 + x) * 4;
  return [
    data.getUint8(o),
    data.getUint8(o + 1),
    data.getUint8(o + 2),
    data.getUint8(o + 3),
  ];
}

int _alphaSum(ByteData data) {
  var sum = 0;
  for (var i = 3; i < data.lengthInBytes; i += 4) {
    sum += data.getUint8(i);
  }
  return sum;
}

Future<void> _pumpStrip(
  WidgetTester tester,
  List<FunetChatStatusItem> items, {
  ValueChanged<FunetChatStatusItem>? onStatusTap,
  VoidCallback? onCreateStatus,
  Size size = const Size(390, 844),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: FunetChatStatusStrip(
          items: items,
          onStatusTap: onStatusTap,
          onCreateStatus: onCreateStatus,
        ),
      ),
    ),
  );
  await tester.pump();
}

/// 800 px : le lecteur existant (hors périmètre) déborde avec la police
/// de test sous ~420 px ; même largeur que ses propres tests.
Future<void> _pumpChatRow(
  WidgetTester tester, {
  Size size = const Size(800, 900),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    const MaterialApp(home: Scaffold(body: FunetStatusStrip())),
  );
  await tester.pump();
}

String _viewerAuthor(WidgetTester tester) => tester
        .widget<Text>(find.byKey(const ValueKey('status-viewer-author')))
        .data ??
    '';

void main() {
  setUpAll(() => HttpOverrides.global = _TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  final sample = [
    _item('me', 'Votre statut', mine: true),
    _item('lea', 'Léa', online: true, unread: true),
    _item('thomas', 'Thomas', unread: true),
    _item('chloe', 'Chloé', hasStatus: false),
  ];

  group('FunetChatStatusStrip — composant', () {
    testWidgets('1 — Votre statut en premier, libellé exact', (tester) async {
      await _pumpStrip(tester, sample);
      expect(find.text('Votre statut'), findsOneWidget);
      final first = tester.getTopLeft(find.text('Votre statut')).dx;
      expect(first, lessThan(tester.getTopLeft(find.text('Léa')).dx));
    });

    testWidgets('2 — bouton + (29 px) déclenche onCreateStatus',
        (tester) async {
      var created = 0;
      FunetChatStatusItem? opened;
      await _pumpStrip(
        tester,
        sample,
        onCreateStatus: () => created++,
        onStatusTap: (i) => opened = i,
      );
      final plus = find.byKey(const ValueKey('funet-status-plus'));
      expect(plus, findsOneWidget);
      expect(tester.getSize(plus), const Size(29, 29));

      await tester.tap(plus);
      expect(created, 1);
      await tester.tap(find.text('Votre statut'));
      expect(created, 2);
      expect(opened, isNull);
    });

    testWidgets('3/4 — anneau avec statut, aucun anneau sans statut',
        (tester) async {
      await _pumpStrip(tester, sample);
      expect(_ringOf(tester, 'Léa').state, FunetProfileRingState.status);
      expect(_ringOf(tester, 'Chloé').state, FunetProfileRingState.none);
    });

    testWidgets('5/6 — non lu = éclairage, lu = sans éclairage',
        (tester) async {
      await _pumpStrip(tester, [
        _item('a', 'Nonlu', unread: true),
        _item('b', 'Lu'),
      ]);
      expect(_ringOf(tester, 'Nonlu').hasUnreadStatus, isTrue);
      expect(_ringOf(tester, 'Lu').hasUnreadStatus, isFalse);
    });

    testWidgets('7/8 — pastille verte (18 px) uniquement si online',
        (tester) async {
      await _pumpStrip(tester, [
        _item('me', 'Votre statut', mine: true, online: true),
        _item('on', 'Online', online: true),
        _item('off', 'Offline'),
      ]);
      final dot = find.byKey(const ValueKey('funet-status-online'));
      expect(dot, findsOneWidget);
      expect(tester.getSize(dot), const Size(18, 18));
      expect(
        find.descendant(
          of: find.ancestor(of: find.text('Online'), matching: find.byType(Column)).first,
          matching: dot,
        ),
        findsOneWidget,
      );
    });

    testWidgets('9 — anneau dessiné autour de la photo (3 px)',
        (tester) async {
      final data = await _renderRing(tester);
      expect(_px(data, 41, 1)[3], greaterThan(0), reason: 'haut de l’anneau');
      expect(_px(data, 41, 41)[3], 0, reason: 'centre dégagé (photo)');
      expect(_px(data, 41, 10)[3], 0, reason: 'anneau séparé du profil');
    });

    testWidgets('10 — anneau bleu uniforme, sans dégradé', (tester) async {
      final data = await _renderRing(tester);
      final top = _px(data, 41, 3);
      final right = _px(data, 78, 41);
      final left = _px(data, 3, 41);
      expect(top[2], greaterThan(top[0]));
      expect((top[2] - right[2]).abs(), lessThan(30));
      expect((right[2] - left[2]).abs(), lessThan(30));
      expect(FunetStatusRingPainter.funetBlue, const Color(0xFF168CFF));
    });

    testWidgets('11 — cercle fermé', (tester) async {
      final data = await _renderRing(tester);
      expect(_px(data, 41, 78)[3], greaterThan(0), reason: 'bas peint');
      expect(_px(data, 80, 41)[3], greaterThan(0));
      expect(_px(data, 1, 41)[3], greaterThan(0));
    });

    testWidgets('anneau : sans statut rien n’est peint, non lu ne s’embrase pas',
        (tester) async {
      final none = await _renderRing(tester, hasStatus: false);
      expect(_alphaSum(none), 0);
      final read = await _renderRing(tester);
      final unread = await _renderRing(tester, unread: true);
      expect(_alphaSum(unread), _alphaSum(read));
    });

    testWidgets('12/13/14 — nom court entier, nom long en ellipsis',
        (tester) async {
      await _pumpStrip(
        tester,
        [
          _item('s', 'Léa'),
          _item('l', 'Maximilien-Alexandre de la Fontaine-Beaumont'),
        ],
        size: const Size(320, 640),
      );
      expect(tester.takeException(), isNull);
      final long = tester.widget<Text>(
        find.text('Maximilien-Alexandre de la Fontaine-Beaumont'),
      );
      expect(long.maxLines, 1);
      expect(long.overflow, TextOverflow.ellipsis);
      expect(long.style?.fontSize, 13);
      final shortW = tester.getSize(find.text('Léa')).width;
      final longW = tester
          .getSize(find.text('Maximilien-Alexandre de la Fontaine-Beaumont'))
          .width;
      expect(longW, lessThanOrEqualTo(72 + 12));
      expect(shortW, lessThan(longW));
    });

    testWidgets('15 — scroll horizontal', (tester) async {
      final many = List.generate(12, (i) => _item('u$i', 'User$i'));
      await _pumpStrip(tester, many, size: const Size(360, 800));
      final list = tester.widget<ListView>(find.byType(ListView));
      expect(list.scrollDirection, Axis.horizontal);
      await tester.drag(find.byType(ListView), const Offset(-250, 0));
      await tester.pump(const Duration(milliseconds: 400));
      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position;
      expect(position.pixels, greaterThan(0));
      expect(tester.takeException(), isNull);
    });

    testWidgets('23 — petit écran (320 px) sans overflow', (tester) async {
      await _pumpStrip(tester, sample, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
      expect(find.byType(ClipOval), findsWidgets);
      final clip = tester.getSize(find.byType(ClipOval).first);
      expect(clip.width, closeTo(72, 2));
      expect(clip.height, closeTo(72, 2));
    });

    testWidgets('24/25 — grand écran / web : même taille, plus d’éléments',
        (tester) async {
      final many = List.generate(14, (i) => _item('u$i', 'User$i'));
      await _pumpStrip(tester, many, size: const Size(360, 800));
      final small = find.byType(ClipOval).evaluate().length;
      await _pumpStrip(tester, many, size: const Size(1400, 900));
      final large = find.byType(ClipOval).evaluate().length;
      expect(large, greaterThan(small));
      final clip = tester.getSize(find.byType(ClipOval).first);
      expect(clip.width, closeTo(72, 2));
      expect(clip.height, closeTo(72, 2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('échelle de texte 2× : pas d’overflow vertical',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Scaffold(body: FunetChatStatusStrip(items: sample)),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('FunetStatusStrip — rangée Chat (données existantes)', () {
    setUp(() => StatusStateRepository.instance.seedFromStrip());

    testWidgets('ordre métier conservé, une seule rangée', (tester) async {
      await _pumpChatRow(tester);
      expect(find.byType(FunetChatStatusStrip), findsOneWidget);
      expect(find.text('Statuts'), findsOneWidget);
      final strip = tester.widget<FunetChatStatusStrip>(
        find.byType(FunetChatStatusStrip),
      );
      final ids = strip.items.map((i) => i.id).toList();
      expect(
        ids,
        StatusStateRepository.instance.entries.map((e) => e.id).toList(),
      );
      expect(strip.items.first.isYourStatus, isTrue);
      expect(strip.items.first.name, 'Votre statut');
    });

    testWidgets('présence existante : UserProfile.online', (tester) async {
      await _pumpChatRow(tester);
      final strip = tester.widget<FunetChatStatusStrip>(
        find.byType(FunetChatStatusStrip),
      );
      final byName = {for (final i in strip.items) i.name: i};
      expect(byName['SkyRift']!.isOnline, isTrue);
      expect(byName['OceanRae']!.isOnline, isFalse);
      expect(byName['Aiko']!.isOnline, isTrue);
    });

    testWidgets('16 — toucher un statut ouvre le viewer existant',
        (tester) async {
      await _pumpChatRow(tester);
      await tester.tap(find.text('SkyRift'));
      await tester.pumpAndSettle();
      expect(find.byType(StoryViewerPage), findsOneWidget);
      expect(_viewerAuthor(tester), 'SkyRift');
    });

    testWidgets('17 — statut du milieu', (tester) async {
      await _pumpChatRow(tester);
      await tester.tap(find.text('Neville'));
      await tester.pumpAndSettle();
      expect(_viewerAuthor(tester), 'Neville');
    });

    testWidgets('18 — dernier statut', (tester) async {
      await _pumpChatRow(tester, size: const Size(800, 900));
      await tester.tap(find.text('Aiko'));
      await tester.pumpAndSettle();
      expect(_viewerAuthor(tester), 'Aiko Vibe');
    });

    testWidgets('19 — retour au Chat', (tester) async {
      await _pumpChatRow(tester);
      await tester.tap(find.text('Neville'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(FunetSymbols.close));
      await tester.pumpAndSettle();
      expect(find.byType(StoryViewerPage), findsNothing);
      expect(find.byType(FunetChatStatusStrip), findsOneWidget);
    });

    testWidgets('20/21 — compteur existant mis à jour après lecture',
        (tester) async {
      await _pumpChatRow(tester);
      final before = ChatStatusCounter.statusCount;
      expect(before, greaterThan(0));
      expect(find.text(ChatStatusCounter.display), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(_ringOf(tester, 'SkyRift').hasUnreadStatus, isTrue);

      await tester.tap(find.text('SkyRift'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(FunetSymbols.close));
      await tester.pumpAndSettle();

      expect(ChatStatusCounter.statusCount, lessThan(before));
      expect(_ringOf(tester, 'SkyRift').hasUnreadStatus, isFalse);
      expect(_ringOf(tester, 'SkyRift').state, FunetProfileRingState.status);
    });

    testWidgets('22 — expiration : plus d’anneau, compteur réduit',
        (tester) async {
      await _pumpChatRow(tester);
      final before = ChatStatusCounter.statusCount;
      StatusStateRepository.instance.markExpired('status-c3');
      await tester.pump();
      expect(_ringOf(tester, 'Neville').state, FunetProfileRingState.none);
      expect(ChatStatusCounter.statusCount, before - 1);
    });

    testWidgets('bouton + ouvre le compositeur Story existant',
        (tester) async {
      await _pumpChatRow(tester);
      await tester.tap(find.byKey(const ValueKey('funet-status-plus')));
      await tester.pumpAndSettle();
      final page = tester.widget<PublishCreatePage>(
        find.byType(PublishCreatePage),
      );
      expect(page.type, PublishType.story);
    });

    testWidgets('petit et grand écran sans overflow', (tester) async {
      await _pumpChatRow(tester, size: const Size(320, 568));
      expect(tester.takeException(), isNull);
      await _pumpChatRow(tester, size: const Size(1440, 900));
      expect(tester.takeException(), isNull);
    });
  });
}
