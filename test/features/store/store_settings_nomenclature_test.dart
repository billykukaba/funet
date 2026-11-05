import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/features/home/presentation/home_page.dart';
import 'package:funet/features/me/presentation/me_page.dart';
import 'package:funet/features/store/presentation/store_page.dart';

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
  setUpAll(() {
    HttpOverrides.global = _TestHttpOverrides();
  });

  tearDownAll(() {
    HttpOverrides.global = null;
  });

  void ignoreKnownNoise() {
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      final msg = details.exceptionAsString();
      if (msg.contains('overflowed') || msg.contains('ListTile background')) {
        return;
      }
      previous?.call(details);
    };
    addTearDown(() => FlutterError.onError = previous);
  }

  testWidgets('StorePage : titre et sous-titre centre Paramètres', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const StorePage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Paramètres'), findsOneWidget);
    expect(find.text('Centre de paramètres FUNET'), findsOneWidget);
    expect(find.text('FUNET Store'), findsNothing);
    expect(find.text('Store'), findsNothing);
  });

  testWidgets('Home — plus d’accès Store/Paramètres dans l’en-tête', (
    tester,
  ) async {
    ignoreKnownNoise();
    tester.view.physicalSize = const Size(430, 900);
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

    expect(find.byTooltip('Paramètres'), findsNothing);
    expect(find.byTooltip('Store'), findsNothing);
    expect(find.byType(StorePage), findsNothing);
    expect(find.byTooltip('Search'), findsOneWidget);
    expect(find.byTooltip('Suivre'), findsOneWidget);
    expect(find.byTooltip('Alertes'), findsOneWidget);
  });

  testWidgets('Moi → Paramètres ouvre la même StorePage', (tester) async {
    ignoreKnownNoise();
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const MePage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Paramètres'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.text('Paramètres'),
      ),
      findsOneWidget,
    );
    expect(find.text('Centre de paramètres FUNET'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.text('Paramètres'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(StorePage), findsOneWidget);
    expect(find.text('Centre de paramètres FUNET'), findsWidgets);
  });
}
