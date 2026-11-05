import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/settings/data/chat_settings_data.dart';
import 'package:funet/core/settings/data/discover_settings_data.dart';
import 'package:funet/core/settings/data/flow_settings_data.dart';
import 'package:funet/core/settings/data/fusion_settings_data.dart';
import 'package:funet/core/settings/data/home_settings_data.dart';
import 'package:funet/core/settings/data/moi_settings_data.dart';
import 'package:funet/core/settings/data/store_settings_data.dart';
import 'package:funet/core/settings/funet_setting_detail_page.dart';
import 'package:funet/core/settings/funet_setting_leaf_page.dart';
import 'package:funet/core/settings/funet_settings_design.dart';
import 'package:funet/core/settings/funet_settings_hub_page.dart';
import 'package:funet/core/settings/funet_settings_store.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/widgets/funet_profile_ring.dart';
import 'package:funet/features/channels/presentation/my_channels_page.dart';
import 'package:funet/features/profile/presentation/user_profile_page.dart';
import 'package:funet/features/store/presentation/discovert_favorites_page.dart';
import 'package:funet/features/store/presentation/funet_payments_hub_page.dart';
import 'package:funet/features/store/presentation/funet_trust_center_page.dart';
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

/// Entrées du catalogue global (données). « Support & aide » reste en data
/// comme source des options FAQ / Contacter / Signaler, mais n’est plus une
/// tuile top-level du centre Paramètres (Phase C).
const _storeLabels = [
  'Paramètres du compte',
  'Personnalisation du profil',
  'Gestion des Chaînes',
  'Langue',
  'Accessibilité',
  'Confidentialité',
  'Sécurité',
  'Notifications globales',
  'Publications enregistrées',
  'Discovert favoris',
  'Téléchargements',
  'Assistant IA',
  'Monétisation & créateurs',
  'Centre de confiance',
  'Support & aide',
];

/// Tuiles du bloc principal exposées sur StorePage (hors Support & aide).
const _storeMainUiLabels = [
  'Paramètres du compte',
  'Personnalisation du profil',
  'Gestion des Chaînes',
  'Langue',
  'Accessibilité',
  'Confidentialité',
  'Sécurité',
  'Notifications globales',
  'Publications enregistrées',
  'Discovert favoris',
  'Téléchargements',
  'Assistant IA',
  'Monétisation & créateurs',
  'Centre de confiance',
];

const _spaceLabels = ['Home', 'Flow', 'Découvrir', 'Chat', 'Fusion'];

Widget _app(Widget home) => MaterialApp(theme: FunetTheme.theme, home: home);

Future<void> _tall(WidgetTester tester, {double width = 430}) async {
  await tester.binding.setSurfaceSize(Size(width, 4200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
}

void _ignoreListTileNoise() {
  final previous = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exceptionAsString().contains('ListTile background')) return;
    previous?.call(details);
  };
  addTearDown(() => FlutterError.onError = previous);
}

Future<void> _back(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Retour').last);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => HttpOverrides.global = _TestHttpOverrides());
  tearDownAll(() => HttpOverrides.global = null);

  group('Données — aucun paramètre disparu, aucun doublon', () {
    test('15 entrées globales conservées dans storeSettingsSections', () {
      final labels = [
        for (final s in storeSettingsSections)
          for (final i in s.items) i.label,
      ];
      expect(labels.toSet(), _storeLabels.toSet());
      expect(labels.length, labels.toSet().length);
      expect(
        storeSettingsSections.map((s) => s.title),
        [
          'Compte',
          'Apparence',
          'Confidentialité et sécurité',
          'Communication',
          'Données',
          'FUNET Intelligence',
          'Aide',
        ],
      );
    });

    test('hub Home : pas de réinjection du catalogue global (Phase B)', () {
      final homeLabels = [
        for (final s in homeSettingsConfig.sections)
          for (final i in s.items) i.label,
      ];
      final globalLabels = [
        for (final s in storeSettingsSections)
          for (final i in s.items) i.label,
      ];

      // Même contenu que les sections feature (pas de spread store).
      expect(homeSettingsConfig.sections.length, homeFeatureSettingsSections.length);
      expect(homeLabels, [
        for (final s in homeFeatureSettingsSections)
          for (final i in s.items) i.label,
      ]);

      for (final global in globalLabels) {
        expect(
          homeLabels.contains(global),
          isFalse,
          reason: 'doublon global dans hub Home: $global',
        );
      }

      // Réglages propres à Home préservés.
      for (final label in const [
        'Personnalisation du feed',
        'Stories',
        'Notifications Home',
        'Fond personnalisé',
        'Thème & apparence',
        'Perception et consentement',
        'Studio créatif',
        'Missions autonomes',
      ]) {
        expect(homeLabels, contains(label));
      }

      expect(homeSettingsConfig.badge, isNull);
    });

    test('couleurs sémantiques stables', () {
      Color c(String label, [IconData icon = FunetSymbols.settings]) =>
          FunetSettingsColors.forSetting(icon: icon, label: label);
      expect(c('Paramètres du compte'), FunetSettingsColors.account);
      expect(c('Langue'), FunetSettingsColors.appearance);
      expect(c('Confidentialité'), FunetSettingsColors.privacy);
      expect(c('Notifications globales'), FunetSettingsColors.notifications);
      expect(c('Chat'), FunetSettingsColors.messages);
      expect(c('Téléchargements'), FunetSettingsColors.storage);
      expect(c('Fusion'), FunetSettingsColors.fusion);
      expect(c('Assistant IA'), FunetSettingsColors.omni);
      expect(c('Accessibilité'), FunetSettingsColors.accessibility);
      expect(c('Support & aide'), FunetSettingsColors.help);
    });
  });

  group('Page principale (Store → paramètres)', () {
    testWidgets(
      'nomenclature Phase A : titre Paramètres, pas boutique',
      (tester) async {
      await _tall(tester);
      await tester.pumpWidget(_app(const StorePage()));
      await tester.pumpAndSettle();

      expect(find.text('Paramètres'), findsOneWidget);
      expect(find.text('Centre de paramètres FUNET'), findsOneWidget);
      expect(find.text('FUNET Store'), findsNothing);
      expect(find.text('Store'), findsNothing);
    });

    testWidgets('ouverture : profil + max 3 blocs, toutes les entrées',
        (tester) async {
      await _tall(tester);
      await tester.pumpWidget(_app(const StorePage()));
      await tester.pumpAndSettle();

      expect(find.byType(FunetSettingsScaffold), findsOneWidget);
      expect(find.text('Paramètres'), findsOneWidget);
      expect(find.text('Centre de paramètres FUNET'), findsOneWidget);
      expect(find.byTooltip('Retour'), findsOneWidget);
      expect(find.byTooltip('Rechercher'), findsOneWidget);

      // Zone profil centrée avec l'anneau officiel existant.
      expect(find.byType(FunetSettingsProfileHeader), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(FunetSettingsProfileHeader),
          matching: find.byType(FunetProfileRing),
        ),
        findsOneWidget,
      );
      expect(find.text('Voir mon profil'), findsOneWidget);

      // Exactement 3 cartes (pas plus).
      expect(find.byType(FunetSettingsSection), findsNWidgets(3));
      expect(find.text('AIDE ET INFORMATIONS'), findsOneWidget);
      expect(find.text('CONNEXION ET COMPTES'), findsOneWidget);
      // Anciens titres de sous-blocs absents.
      for (final title in [
        'PROFIL',
        'COMPTE',
        'APPARENCE',
        'CONFIDENTIALITÉ ET SÉCURITÉ',
        'COMMUNICATION',
        'DONNÉES',
        'ESPACES FUNET',
        'FUNET INTELLIGENCE',
        'COMPTE ET SESSION',
      ]) {
        expect(find.text(title), findsNothing, reason: title);
      }

      for (final label in [
        ..._storeMainUiLabels,
        ..._spaceLabels,
        'Profil & activité',
        'Sessions actives',
        'Ajouter un compte',
        'Se déconnecter',
        'Supprimer le compte',
        'FAQ',
        'Contacter le support',
        'Signaler un problème',
      ]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
      // Phase C : pas de tuile « Support & aide » (doublon des 3 actions).
      expect(find.text('Support & aide'), findsNothing);

      // Bloc 1 : moi + 14 store (hors Support) + 5 espaces = 20
      // Bloc 2 : FAQ + Contacter + Signaler = 3
      // Bloc 3 : Sessions + Ajouter + Déconnecter + Supprimer = 4
      expect(find.byType(FunetSettingsTile), findsNWidgets(27));
      expect(find.byType(FunetSettingsIcon), findsNWidgets(27));
      // Aucune ligne horizontale entre les éléments des 3 blocs.
      expect(find.byType(Divider), findsNothing);
      final sections = tester.widgetList<FunetSettingsSection>(
        find.byType(FunetSettingsSection),
      );
      expect(sections.length, 3);
      for (final section in sections) {
        expect(section.showDividers, isFalse);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('navigation vers chaque sous-page + retour', (tester) async {
      _ignoreListTileNoise();
      await _tall(tester);
      await tester.pumpWidget(_app(const StorePage()));
      await tester.pumpAndSettle();

      final special = <String, Type>{
        'Confidentialité': FunetMessagingModePage,
        'Gestion des Chaînes': MyChannelsPage,
        'Discovert favoris': DiscovertFavoritesPage,
        'Centre de confiance': FunetTrustCenterPage,
        'Monétisation & créateurs': FunetPaymentsHubPage,
      };

      for (final label in _storeMainUiLabels) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        final type = special[label];
        if (type != null) {
          expect(find.byType(type), findsOneWidget, reason: label);
          tester.state<NavigatorState>(find.byType(Navigator)).pop();
          await tester.pumpAndSettle();
        } else {
          expect(find.byType(FunetSettingDetailPage), findsOneWidget,
              reason: label);
          await _back(tester);
        }
        expect(find.byType(StorePage), findsOneWidget, reason: label);
        expect(tester.takeException(), isNull, reason: label);
      }

      for (final label in [
        'FAQ',
        'Contacter le support',
        'Signaler un problème',
      ]) {
        await tester.tap(find.text(label).first);
        await tester.pumpAndSettle();
        expect(find.byType(FunetSettingDetailPage), findsOneWidget,
            reason: label);
        await _back(tester);
        expect(find.byType(StorePage), findsOneWidget, reason: label);
      }

      for (final label in _spaceLabels) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        final hub = tester.widget<FunetSettingsHubPage>(
          find.byType(FunetSettingsHubPage),
        );
        expect(hub.config.featureTitle, label);
        await _back(tester);
        expect(tester.takeException(), isNull, reason: label);
      }

      await tester.tap(find.text('Profil & activité'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<FunetSettingsHubPage>(find.byType(FunetSettingsHubPage))
            .config
            .featureTitle,
        'Moi',
      );
    });

    testWidgets('recherche : filtre, aucun résultat, fermeture',
        (tester) async {
      await _tall(tester);
      await tester.pumpWidget(_app(const StorePage()));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Rechercher'));
      await tester.pumpAndSettle();
      expect(find.byType(FunetSettingsSearchField), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'notif');
      await tester.pumpAndSettle();
      expect(find.text('Notifications globales'), findsOneWidget);
      expect(find.text('Langue'), findsNothing);
      expect(find.byType(FunetSettingsProfileHeader), findsNothing);

      // Recherche aussi dans les options (2FA → Sécurité).
      await tester.enterText(find.byType(TextField), '2fa');
      await tester.pumpAndSettle();
      expect(find.text('Sécurité'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pumpAndSettle();
      expect(find.text('Aucun paramètre trouvé'), findsOneWidget);

      await tester.tap(find.byTooltip('Rechercher'));
      await tester.pumpAndSettle();
      expect(find.byType(FunetSettingsSearchField), findsNothing);
      expect(find.text('Langue'), findsOneWidget);
    });

    testWidgets('profil → page profil existante', (tester) async {
      await _tall(tester);
      await tester.pumpWidget(_app(const StorePage()));
      await tester.pumpAndSettle();
      expect(find.byType(FunetAvatar), findsOneWidget);

      await tester.tap(find.byType(FunetSettingsProfileHeader));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(UserProfilePage), findsOneWidget);
    });
  });

  group('Sous-pages — switches, valeurs, persistance', () {
    testWidgets('switch inline persistant (Sécurité → 2FA)', (tester) async {
      await _tall(tester);
      await tester.pumpWidget(_app(const StorePage()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sécurité'));
      await tester.pumpAndSettle();
      expect(find.text('Authentification 2FA'), findsOneWidget);
      expect(find.byType(FunetSettingsSwitch), findsNWidgets(2));

      const key = 'Sécurité::Authentification 2FA';
      final before = FunetSettingsStore.instance.toggle(key);
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(FunetSettingsStore.instance.toggle(key), !before);

      await _back(tester);
      await tester.tap(find.text('Sécurité'));
      await tester.pumpAndSettle();
      final sw = tester.widget<Switch>(find.byType(Switch).first);
      expect(sw.value, !before);
    });

    testWidgets('valeur affichée + choix persistant (Langue)', (tester) async {
      await _tall(tester);
      await tester.pumpWidget(_app(const StorePage()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Langue'));
      await tester.pumpAndSettle();
      expect(find.byType(FunetSettingsValue), findsOneWidget);
      expect(find.text('Français'), findsOneWidget);

      await tester.tap(find.text('Langue de l\'interface'));
      await tester.pumpAndSettle();
      expect(find.byType(FunetSettingLeafPage), findsOneWidget);
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(
        FunetSettingsStore.instance.choice('Langue::Langue de l\'interface'),
        'English',
      );

      await _back(tester);
      expect(find.text('English'), findsOneWidget);
      FunetSettingsStore.instance
          .setChoice('Langue::Langue de l\'interface', 'Français');
    });

    testWidgets('action → page feuille + SnackBar conservé', (tester) async {
      await _tall(tester);
      await tester.pumpWidget(_app(const StorePage()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Signaler un problème').first);
      await tester.pumpAndSettle();
      expect(find.byType(FunetSettingDetailPage), findsOneWidget);
      await tester.tap(find.text('Signaler un problème').last);
      await tester.pumpAndSettle();
      expect(find.byType(FunetSettingLeafPage), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Signaler'));
      await tester.pump();
      expect(find.byType(SnackBar), findsOneWidget);
    });
  });

  group('Hubs de fonctionnalité — même langage visuel', () {
    final configs = {
      'Moi': moiSettingsConfig,
      'Chat': chatSettingsConfig,
      'Flow': flowSettingsConfig,
      'Home': homeSettingsConfig,
      'Découvrir': discoverSettingsConfig,
      'Fusion': fusionSettingsConfig,
    };

    for (final entry in configs.entries) {
      testWidgets('hub ${entry.key} : toutes les entrées présentes',
          (tester) async {
        await _tall(tester);
        await tester.pumpWidget(
          _app(FunetSettingsHubPage(config: entry.value)),
        );
        await tester.pumpAndSettle();
        expect(find.text(entry.key), findsWidgets);
        final count = entry.value.sections
            .fold<int>(0, (n, s) => n + s.items.length);
        expect(find.byType(FunetSettingsTile), findsNWidgets(count));
        for (final s in entry.value.sections) {
          expect(find.text(s.title.toUpperCase()), findsWidgets);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('hub Chat → sous-page Appels (switches)', (tester) async {
      await _tall(tester);
      await tester.pumpWidget(_app(FunetSettingsHubPage(config: chatSettingsConfig)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Appels').last);
      await tester.pumpAndSettle();
      expect(find.byType(FunetSettingDetailPage), findsOneWidget);
      expect(find.byType(FunetSettingsSwitch), findsNWidgets(3));
    });
  });

  group('Responsive / fond personnalisé', () {
    testWidgets('petits et grands écrans sans overflow', (tester) async {
      for (final size in const [
        Size(320, 640),
        Size(390, 844),
        Size(820, 1180),
        Size(1920, 1080),
      ]) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpWidget(_app(const StorePage()));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$size');

        await tester.pumpWidget(
          _app(FunetSettingsHubPage(config: chatSettingsConfig)),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'hub $size');
      }
      // Contenu centré et plafonné sur desktop/web.
      final cardWidth = tester
          .getSize(find.byType(FunetSettingsSection).first)
          .width;
      expect(cardWidth, lessThanOrEqualTo(720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
    });

    testWidgets('fond « Réglages » personnalisé conservé', (tester) async {
      await tester.pumpWidget(_app(const StorePage()));
      await tester.pumpAndSettle();
      expect(find.byType(FunetBackgroundLayer), findsNothing);

      FunetBackgroundStore.instance.setSolidColor(
        FunetBackgroundScope.settings,
        const Color(0xFF112233),
      );
      addTearDown(
        () => FunetBackgroundStore.instance.reset(FunetBackgroundScope.settings),
      );
      await tester.pumpAndSettle();
      expect(find.byType(FunetBackgroundLayer), findsOneWidget);
    });
  });
}
