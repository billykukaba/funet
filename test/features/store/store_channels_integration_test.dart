import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/channels/funet_channel_repository.dart';
import 'package:funet/core/settings/data/store_settings_data.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/features/channels/channel_navigation.dart';
import 'package:funet/features/channels/presentation/channel_profile_page.dart';
import 'package:funet/features/channels/presentation/create_channel_page.dart';
import 'package:funet/features/channels/presentation/edit_channel_page.dart';
import 'package:funet/features/channels/presentation/manage_channel_page.dart';
import 'package:funet/features/channels/presentation/my_channels_page.dart';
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

  setUp(() {
    LocalFunetChannelRepository.instance.clearForTests();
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

  test('catalogue Store : une seule entrée Gestion des Chaînes → MyChannels', () {
    final items = [
      for (final s in storeSettingsSections)
        for (final i in s.items) i,
    ];
    final channelItems =
        items.where((i) => i.label == 'Gestion des Chaînes').toList();
    expect(channelItems, hasLength(1));
    expect(channelItems.single.onTap, isNotNull);
    expect(
      identical(
        channelItems.single.onTap,
        ChannelNavigation.openMyChannels,
      ),
      isTrue,
      reason: 'doit réutiliser ChannelNavigation, pas un second parcours',
    );
    expect(
      items.where((i) => i.label == 'Mes Chaînes'),
      isEmpty,
      reason: 'libellé Store = Gestion des Chaînes ; Mes Chaînes = page cible',
    );
  });

  testWidgets('Store expose Gestion des Chaînes → MyChannelsPage', (tester) async {
    ignoreKnownNoise();
    await tester.binding.setSurfaceSize(const Size(430, 4200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: FunetTheme.theme, home: const StorePage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Gestion des Chaînes'), findsOneWidget);
    expect(find.text('Monétisation & créateurs'), findsOneWidget);
    expect(find.text('Centre de confiance'), findsOneWidget);
    expect(find.byTooltip('Mes Chaînes'), findsOneWidget);
    expect(find.byTooltip('Rechercher'), findsOneWidget);

    await tester.tap(find.text('Gestion des Chaînes'));
    await tester.pumpAndSettle();

    expect(find.byType(MyChannelsPage), findsOneWidget);
    expect(find.text('Mes Chaînes'), findsWidgets);
    expect(find.byType(StorePage), findsNothing);
  });

  testWidgets('icône Store Mes Chaînes ouvre la liste', (tester) async {
    ignoreKnownNoise();
    await tester.binding.setSurfaceSize(const Size(430, 4200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: FunetTheme.theme, home: const StorePage()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mes Chaînes'));
    await tester.pumpAndSettle();
    expect(find.byType(MyChannelsPage), findsOneWidget);
  });

  testWidgets(
    'Moi → Paramètres → Gestion des Chaînes → créer une Chaîne',
    (tester) async {
      ignoreKnownNoise();
      await tester.binding.setSurfaceSize(const Size(430, 4200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(theme: FunetTheme.theme, home: const MePage()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Mes Chaînes'), findsOneWidget);
      expect(find.text('Paramètres'), findsWidgets);

      await tester.tap(
        find.descendant(
          of: find.byType(ListTile),
          matching: find.text('Paramètres'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(StorePage), findsOneWidget);

      await tester.tap(find.text('Gestion des Chaînes'));
      await tester.pumpAndSettle();
      expect(find.byType(MyChannelsPage), findsOneWidget);

      await tester.tap(find.text('Créer une Chaîne'));
      await tester.pumpAndSettle();
      expect(find.byType(CreateChannelPage), findsOneWidget);

      final fields = find.byType(TextField);
      expect(fields, findsAtLeastNWidgets(2));
      await tester.enterText(fields.at(0), 'Studio Store Test');
      await tester.enterText(fields.at(1), 'studio_store_test');
      await tester.tap(find.text('Créer la Chaîne'));
      await tester.pumpAndSettle();

      expect(find.byType(ManageChannelPage), findsOneWidget);
      expect(find.text('Studio Store Test'), findsWidgets);
      expect(find.text('Modifier les informations'), findsOneWidget);

      final ownerId = FunetCurrentUserStore.instance.user.id;
      final owned = LocalFunetChannelRepository.instance.listByOwner(ownerId);
      expect(owned, hasLength(1));
      expect(owned.first.handle, 'studio_store_test');
    },
  );

  testWidgets(
    'Voir le profil / Gérer distincts + édition depuis gestion',
    (tester) async {
      ignoreKnownNoise();
      await tester.binding.setSurfaceSize(const Size(430, 4200));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final ownerId = FunetCurrentUserStore.instance.user.id;
      final a = await LocalFunetChannelRepository.instance.create(
        ownerUserId: ownerId,
        name: 'Chaîne Alpha',
        handle: 'chaine_alpha_st',
        description: 'Desc alpha',
      );
      await LocalFunetChannelRepository.instance.create(
        ownerUserId: ownerId,
        name: 'Chaîne Beta',
        handle: 'chaine_beta_st',
      );

      await tester.pumpWidget(
        MaterialApp(theme: FunetTheme.theme, home: const StorePage()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Mes Chaînes'));
      await tester.pumpAndSettle();
      expect(find.text('Chaîne Alpha'), findsOneWidget);
      expect(find.text('Chaîne Beta'), findsOneWidget);
      expect(find.text('Voir le profil'), findsNWidgets(2));
      expect(find.text('Gérer'), findsNWidgets(2));

      // Cible explicite : carte « Chaîne Beta » → Voir le profil.
      final betaCard = find.ancestor(
        of: find.text('Chaîne Beta'),
        matching: find.byType(Material),
      );
      await tester.tap(
        find.descendant(of: betaCard.first, matching: find.text('Voir le profil')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ChannelProfilePage), findsOneWidget);
      expect(find.text('Chaîne FUNET'), findsOneWidget);
      expect(find.text('Chaîne Beta'), findsWidgets);

      await tester.tap(find.byTooltip('Retour').first);
      await tester.pumpAndSettle();
      expect(find.byType(MyChannelsPage), findsOneWidget);

      // Carte « Chaîne Alpha » → Gérer.
      final alphaCard = find.ancestor(
        of: find.text('Chaîne Alpha'),
        matching: find.byType(Material),
      );
      await tester.tap(
        find.descendant(of: alphaCard.first, matching: find.text('Gérer')),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ManageChannelPage), findsOneWidget);
      expect(find.text('Chaîne Alpha'), findsWidgets);
      expect(a.id, isNotEmpty);

      await tester.tap(find.text('Voir le profil public'));
      await tester.pumpAndSettle();
      expect(find.byType(ChannelProfilePage), findsOneWidget);
      await tester.tap(find.byTooltip('Retour').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Modifier les informations'));
      await tester.pumpAndSettle();
      expect(find.byType(EditChannelPage), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Chaîne Renommée');
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();

      expect(
        LocalFunetChannelRepository.instance.getById(a.id)!.name,
        'Chaîne Renommée',
      );
    },
  );

  testWidgets('non-propriétaire : ManageChannelPage refuse la gestion',
      (tester) async {
    ignoreKnownNoise();
    await tester.binding.setSurfaceSize(const Size(430, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final foreign = await LocalFunetChannelRepository.instance.create(
      ownerUserId: 'u_other_owner',
      name: 'Chaîne Autrui',
      handle: 'chaine_autrui_st',
    );
    expect(ChannelNavigation.canCurrentUserManage(foreign.id), isFalse);

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: ManageChannelPage(channelId: foreign.id),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('pas autorisé'), findsOneWidget);
    expect(find.text('Modifier les informations'), findsNothing);
  });

  testWidgets('Home : pas de Store dans l’en-tête', (tester) async {
    ignoreKnownNoise();
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(theme: FunetTheme.theme, home: const HomePage()),
    );
    await tester.pump();

    expect(find.byTooltip('Paramètres'), findsNothing);
    expect(find.byTooltip('Store'), findsNothing);
    expect(find.byType(StorePage), findsNothing);
  });

  testWidgets('Moi conserve raccourci Mes Chaînes + accès Store', (tester) async {
    ignoreKnownNoise();
    await tester.binding.setSurfaceSize(const Size(430, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: FunetTheme.theme, home: const MePage()),
    );
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.text('Mes Chaînes'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.text('Paramètres'),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(ListTile),
        matching: find.text('Mes Chaînes'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(MyChannelsPage), findsOneWidget);
  });
}
