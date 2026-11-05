import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/data/home_mock_data.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/features/home/presentation/fullscreen/alertes_fullscreen.dart';
import 'package:funet/features/home/presentation/home_page.dart';
import 'package:funet/features/profile/presentation/user_profile_page.dart';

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

Future<void> _pumpAlertes(
  WidgetTester tester, {
  bool asRoute = true,
  List<FunetNotification>? notificationsOverride,
}) async {
  tester.view.physicalSize = const Size(390, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: FunetTheme.theme,
      home: AlertesEmbeddedView(
        asRoute: asRoute,
        notificationsOverride: notificationsOverride,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  setUpAll(() => HttpOverrides.global = _TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  test('icônes par catégorie alignées sur le sheet legacy', () {
    expect(alertCategoryIcon(AlertCategory.likes), FunetSymbols.favorite);
    expect(alertCategoryIcon(AlertCategory.comments), FunetSymbols.chatBubble);
    expect(alertCategoryIcon(AlertCategory.follows), FunetSymbols.personAdd);
    expect(
      alertCategoryIcon(AlertCategory.liveAnnouncements),
      FunetSymbols.sensors,
    );
    expect(
      alertCategoryIcon(AlertCategory.discovertEvents),
      FunetSymbols.event,
    );
    expect(
      alertCategoryIcon(AlertCategory.mentions),
      FunetSymbols.alternateEmail,
    );
    expect(alertCategoryIcon(AlertCategory.messages), FunetSymbols.send);
  });

  test('contrats données inchangés — catalogue mock', () {
    expect(HomeMockData.notifications, isNotEmpty);
    expect(AlertCategory.values.length, 7);
    expect(HomeMockData.alertCategoryLabel(AlertCategory.likes), 'Likes');
    expect(
      HomeMockData.alertCategoryLabel(AlertCategory.comments),
      'Commentaires',
    );
    expect(
      HomeMockData.alertCategoryLabel(AlertCategory.follows),
      'Abonnements',
    );
    expect(
      HomeMockData.alertCategoryLabel(AlertCategory.liveAnnouncements),
      'Lives',
    );
  });

  Future<void> _revealFilter(WidgetTester tester, Key key) async {
    final target = find.byKey(key);
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
  }

  Future<void> _revealTile(WidgetTester tester, Key key) async {
    final target = find.byKey(key);
    await tester.scrollUntilVisible(
      target,
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('affichage centre Alertes + catégories filtres', (tester) async {
    await _pumpAlertes(tester);

    expect(find.text('Alertes'), findsOneWidget);
    expect(find.text('Centre de notifications FUNET'), findsOneWidget);
    expect(find.byKey(const Key('alertes-filter-tout')), findsOneWidget);

    for (final category in AlertCategory.values) {
      final key = Key('alertes-filter-${category.name}');
      await _revealFilter(tester, key);
      expect(find.byKey(key), findsOneWidget);
      expect(
        find.text(HomeMockData.alertCategoryLabel(category)),
        findsWidgets,
      );
    }

    expect(find.text('Invitation Fusion'), findsOneWidget);
    expect(find.byKey(const Key('alertes-empty')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filtre Likes — seules les alertes likes', (tester) async {
    await _pumpAlertes(tester);

    final likesKey = Key('alertes-filter-${AlertCategory.likes.name}');
    await _revealFilter(tester, likesKey);
    await tester.tap(find.byKey(likesKey));
    await tester.pumpAndSettle();

    expect(find.text('Nouveau like'), findsOneWidget);
    expect(find.text('Commentaire'), findsNothing);
    expect(find.text('Nouvel abonné'), findsNothing);
    expect(find.byKey(const Key('alertes-empty')), findsNothing);
  });

  testWidgets('filtre Tout restaure la liste complète', (tester) async {
    await _pumpAlertes(tester);

    final messagesKey = Key('alertes-filter-${AlertCategory.messages.name}');
    await _revealFilter(tester, messagesKey);
    await tester.tap(find.byKey(messagesKey));
    await tester.pumpAndSettle();
    expect(find.text('Nouveau like'), findsNothing);

    const toutKey = Key('alertes-filter-tout');
    await _revealFilter(tester, toutKey);
    await tester.tap(find.byKey(toutKey));
    await tester.pumpAndSettle();
    expect(find.text('Invitation Fusion'), findsOneWidget);

    await _revealTile(
      tester,
      Key(
        'alertes-tile-${HomeMockData.notifications.firstWhere((n) => n.title == 'Message').stableId}',
      ),
    );
    expect(find.text('Message'), findsOneWidget);
  });

  testWidgets('tap avec actorUsername → profil', (tester) async {
    await _pumpAlertes(tester);

    final withActor = HomeMockData.notifications.firstWhere(
      (n) => n.id == 'alert-fusion-invite',
    );
    final tileKey = Key('alertes-tile-${withActor.stableId}');
    await _revealTile(tester, tileKey);
    await tester.tap(find.byKey(tileKey));
    await tester.pumpAndSettle();

    expect(find.byType(UserProfilePage), findsOneWidget);
  });

  testWidgets('tap sans actorUsername → pas de navigation', (tester) async {
    await _pumpAlertes(tester);

    final withoutActor = HomeMockData.notifications.firstWhere(
      (n) => n.id == 'alert-live-started',
    );
    final tileKey = Key('alertes-tile-${withoutActor.stableId}');
    await _revealTile(tester, tileKey);
    await tester.tap(find.byKey(tileKey));
    await tester.pumpAndSettle();

    expect(find.byType(UserProfilePage), findsNothing);
    expect(find.text('Alertes'), findsOneWidget);
  });

  testWidgets('état vide après filtrage (override test)', (tester) async {
    await _pumpAlertes(
      tester,
      notificationsOverride: const [],
    );

    expect(find.byKey(const Key('alertes-empty')), findsOneWidget);
    expect(find.text('Aucune alerte'), findsOneWidget);
    expect(find.textContaining('Tes alertes FUNET'), findsOneWidget);
  });

  testWidgets('badge Home — compteur = longueur notifications (inchangé)',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const HomePage(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final count = HomeMockData.notifications.length;
    final label = count > 9 ? '9+' : '$count';
    expect(find.text(label), findsWidgets);
    expect(find.byTooltip('Alertes'), findsOneWidget);

    // Les pastilles de statut programment Future.delayed(36 ms × index).
    // Après 50 ms, le délai de 72 ms est encore actif. On le laisse
    // s’écouler, ainsi que l’animation d’apparition qu’il déclenche.
    await tester.pump(const Duration(milliseconds: 400));
  });
}
