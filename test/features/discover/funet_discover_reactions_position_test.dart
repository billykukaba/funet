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

void main() {
  setUpAll(() => HttpOverrides.global = _TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  testWidgets(
    'Discover/Tendances — réactions à droite, ordre, sans cercle',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final live = TendanceMockData.publications.firstWhere(
        (p) => p.type == TendancePublicationType.live,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: Scaffold(
            body: SingleChildScrollView(
              child: TendancePublicationCard(
                publication: live,
                topicRank: 1,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(FunetAiPreviewChip), findsOneWidget);
      expect(find.byType(FunetTrendReactionBar), findsOneWidget);

      final chip = tester.getRect(find.byType(FunetAiPreviewChip));
      final buttons = find.byType(FunetReactionButton);
      expect(buttons, findsNWidgets(4));

      final first = tester.getRect(buttons.first);
      final last = tester.getRect(buttons.at(3));

      expect(first.left, greaterThan(chip.right + 20));
      expect(last.right, lessThanOrEqualTo(390 - 14));

      expect(
        tester.widget<FunetReactionButton>(buttons.at(0)).type,
        FunetReactionType.like,
      );
      expect(
        tester.widget<FunetReactionButton>(buttons.at(1)).type,
        FunetReactionType.comment,
      );
      expect(
        tester.widget<FunetReactionButton>(buttons.at(2)).type,
        FunetReactionType.share,
      );
      expect(
        tester.widget<FunetReactionButton>(buttons.at(3)).type,
        FunetReactionType.download,
      );
      for (var i = 0; i < 4; i++) {
        expect(
          tester.widget<FunetReactionButton>(buttons.at(i)).outlinedCircle,
          isFalse,
        );
      }
    },
  );
}
