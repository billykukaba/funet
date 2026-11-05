import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/widgets/funet_ai_preview_chip.dart';
import 'package:funet/core/widgets/funet_reaction_system.dart';
import 'package:funet/core/widgets/funet_trend_reaction_bar.dart';
import 'package:funet/core/widgets/publications/discovert_content.dart';
import 'package:funet/features/home/presentation/fullscreen/tendance_fullscreen.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_publication_card.dart';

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

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: FunetTheme.theme,
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

TendancePublication _livePub() {
  return TendanceMockData.publications.firstWhere(
    (p) => p.type == TendancePublicationType.live,
  );
}

TendancePublication? _secondLivePub() {
  final lives = TendanceMockData.publications
      .where((p) => p.type == TendancePublicationType.live)
      .toList();
  return lives.length > 1 ? lives[1] : null;
}

Future<void> _pumpTendanceHub(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: FunetTheme.theme,
      home: const Scaffold(
        body: TendanceEmbeddedView(asRoute: false, showPageTitle: false),
      ),
    ),
  );
  // Chargement initial ~400 ms.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 450));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => HttpOverrides.global = _TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  testWidgets('TEST 1 — annonce Live proche (Tendances)', (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final live = _livePub();
    await tester.pumpWidget(
      _wrap(
        TendancePublicationCard(publication: live, topicRank: 1),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('LIVE'), findsOneWidget);
    expect(find.byType(FunetAiPreviewChip), findsOneWidget);
    expect(find.byType(FunetTrendReactionBar), findsOneWidget);

    final buttons = find.byType(FunetReactionButton);
    expect(buttons, findsNWidgets(4));
    for (var i = 0; i < 4; i++) {
      expect(
        tester.widget<FunetReactionButton>(buttons.at(i)).outlinedCircle,
        isFalse,
      );
    }
    expect(
      tester.widget<FunetReactionButton>(buttons.at(0)).type,
      FunetReactionType.like,
    );
    expect(
      tester.widget<FunetReactionButton>(buttons.at(3)).type,
      FunetReactionType.download,
    );
  });

  testWidgets('TEST 2 — second Live Tendances (autre session)', (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final live = _secondLivePub();
    expect(live, isNotNull);

    await tester.pumpWidget(
      _wrap(
        TendancePublicationCard(publication: live!, topicRank: 2),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('LIVE'), findsOneWidget);
    expect(find.byType(FunetAiPreviewChip), findsOneWidget);

    final chip = tester.getRect(find.byType(FunetAiPreviewChip));
    final firstBtn = tester.getRect(find.byType(FunetReactionButton).first);
    expect(firstBtn.left, greaterThan(chip.right + 20));
  });

  testWidgets('TEST 3 — rail événements Tendances', (tester) async {
    await _pumpTendanceHub(tester);

    await tester.scrollUntilVisible(
      find.text('Open Day FUNET'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('À venir'), findsOneWidget);
    expect(find.text('Open Day FUNET'), findsOneWidget);
    expect(find.textContaining('Sam 20:00'), findsOneWidget);
    expect(find.textContaining('En ligne'), findsOneWidget);
  });

  testWidgets('TEST 4 — rail lives + événements (identité préservée)',
      (tester) async {
    await _pumpTendanceHub(tester);

    await tester.scrollUntilVisible(
      find.text('En direct maintenant'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('En direct maintenant'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Concert rooftop'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Concert rooftop'), findsOneWidget);
    expect(find.textContaining('Dim 18:30 · Kinshasa'), findsOneWidget);
    // Rails éditoriaux : pas de barre de réactions publications.
    expect(find.byType(FunetTrendReactionBar), findsNothing);
  });

  testWidgets('TEST 5 — Discovert sans date → statut PRÉVU, pas de crash',
      (tester) async {
    await tester.pumpWidget(
      _wrap(
        const SizedBox(
          width: 360,
          height: 202, // 16:9
          child: DiscovertContent(
            title: 'Session sans horaire',
            caption: 'Bientôt',
            mediaUrl: '',
            eventTime: null,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('PRÉVU'), findsOneWidget);
    expect(find.text('Jour et heure à confirmer'), findsOneWidget);
    expect(find.byType(FunetAiPreviewChip), findsNothing);
  });

  testWidgets('TEST 6 — Live Tendances avec Aperçu IA + réactions à droite',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final live = _livePub();
    await tester.pumpWidget(
      _wrap(
        TendancePublicationCard(publication: live, topicRank: 1),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final chip = tester.getRect(find.byType(FunetAiPreviewChip));
    final firstBtn = tester.getRect(find.byType(FunetReactionButton).first);
    expect(firstBtn.left, greaterThan(chip.right + 20));
    expect(firstBtn.top, closeTo(chip.top, 28));
  });

  testWidgets('TEST 7 — publication peu de texte (compte)', (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final account = TendanceMockData.publications.firstWhere(
      (p) => p.type == TendancePublicationType.account,
    );
    await tester.pumpWidget(
      _wrap(
        TendancePublicationCard(publication: account, topicRank: 1),
      ),
    );
    await tester.pump();

    expect(find.text(account.caption), findsOneWidget);
    expect(find.byType(FunetAiPreviewChip), findsOneWidget);
    expect(find.byType(FunetTendanceReactionRow), findsOneWidget);
  });

  testWidgets('TEST 8 — publication beaucoup de texte (fuwrite)', (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fu = TendanceMockData.publications.firstWhere(
      (p) => p.type == TendancePublicationType.fuwrite,
    );
    await tester.pumpWidget(
      _wrap(
        TendancePublicationCard(publication: fu, topicRank: 1),
      ),
    );
    await tester.pump();

    expect(find.byType(FunetAiPreviewChip), findsOneWidget);
    final buttons = find.byType(FunetReactionButton);
    expect(buttons, findsNWidgets(4));
    expect(
      tester.widget<FunetReactionButton>(buttons.at(0)).outlinedCircle,
      isFalse,
    );
  });

  testWidgets('Discovert — dates proches / semaines / mois lisibles',
      (tester) async {
    final now = DateTime.now();
    final cases = <(DateTime, String)>[
      (now.add(const Duration(hours: 2)), '·'),
      (now.add(const Duration(days: 5)), '·'),
      (now.add(const Duration(days: 21)), '/'),
      (now.add(const Duration(days: 100)), '/'),
    ];

    for (final entry in cases) {
      final eventAt = entry.$1;
      final marker = entry.$2;
      await tester.pumpWidget(
        _wrap(
          SizedBox(
            width: 360,
            height: 202,
            child: DiscovertContent(
              title: 'Event',
              caption: 'Caption',
              mediaUrl: '',
              eventTime: eventAt,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.textContaining(marker), findsWidgets);
      expect(find.text('DISCOVERT'), findsOneWidget);
    }
  });
}
