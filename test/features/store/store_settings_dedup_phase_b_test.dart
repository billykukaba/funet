import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/settings/data/home_settings_data.dart';
import 'package:funet/core/settings/data/store_settings_data.dart';
import 'package:funet/core/settings/funet_setting_models.dart';
import 'package:funet/core/settings/funet_settings_design.dart';
import 'package:funet/core/settings/funet_settings_hub_page.dart';
import 'package:funet/features/home/presentation/fullscreen/store_fullscreen.dart';
import 'package:funet/features/omni/presentation/omni_creative_studio_page.dart';
import 'package:funet/features/omni/presentation/omni_mission_page.dart';
import 'package:funet/features/omni/presentation/omni_perception_control_page.dart';
import 'package:funet/features/settings/presentation/background_customization_page.dart';
import 'package:funet/features/store/presentation/store_page.dart';

void main() {
  List<String> labelsOf(List<FunetSettingSection> sections) => [
        for (final s in sections)
          for (final i in s.items) i.label,
      ];

  test('catalogue global intact ; hub Home sans doublons', () {
    final global = labelsOf(storeSettingsSections);
    final home = labelsOf(homeSettingsConfig.sections);

    expect(global.toSet().length, global.length);
    expect(
      {
        'Paramètres du compte',
        'Langue',
        'Accessibilité',
        'Confidentialité',
        'Sécurité',
        'Notifications globales',
        'Support & aide',
      }.difference(global.toSet()),
      isEmpty,
    );

    expect(
      home.toSet().intersection(global.toSet()),
      isEmpty,
      reason: 'aucune entrée globale ne doit apparaître dans le hub Home',
    );
  });

  test('callbacks Home / OMNI préservés', () {
    FunetSettingItem? find(String label) {
      for (final s in homeSettingsConfig.sections) {
        for (final i in s.items) {
          if (i.label == label) return i;
        }
      }
      return null;
    }

    expect(find('Fond personnalisé')?.onTap, isNotNull);
    expect(find('Perception et consentement')?.onTap, OmniPerceptionControlPage.open);
    expect(find('Studio créatif')?.onTap, OmniCreativeStudioPage.open);
    expect(find('Missions autonomes')?.onTap, OmniMissionPage.open);
  });

  testWidgets('hub Home affiche uniquement les sections Home', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: FunetSettingsHubPage(config: homeSettingsConfig),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('FEED'), findsOneWidget);
    expect(find.text('STORIES'), findsOneWidget);
    expect(find.text('NOTIFICATIONS HOME'), findsOneWidget);
    expect(find.text('PERCEPTION OMNI'), findsOneWidget);
    expect(find.text('CRÉATION OMNI'), findsOneWidget);
    expect(find.text('MISSIONS OMNI'), findsOneWidget);

    expect(find.text('Paramètres du compte'), findsNothing);
    expect(find.text('Langue'), findsNothing);
    expect(find.text('Notifications globales'), findsNothing);
    expect(find.text('Support & aide'), findsNothing);
    expect(find.textContaining('paramètres globaux'), findsNothing);

    final tileCount = homeSettingsConfig.sections
        .fold<int>(0, (n, s) => n + s.items.length);
    expect(find.byType(FunetSettingsTile), findsNWidgets(tileCount));
  });

  testWidgets(
    'StoreFullscreen.open ouvre le hub Home (pas StorePage)',
    (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => StoreFullscreen.open(context),
                child: const Text('open-legacy'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('open-legacy'));
    await tester.pumpAndSettle();

    expect(find.byType(StorePage), findsNothing);
    expect(find.byType(FunetSettingsHubPage), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Personnalisation du feed'), findsOneWidget);
    expect(find.text('Paramètres du compte'), findsNothing);
  });

  testWidgets('Fond personnalisé Home : callback conservé', (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: FunetSettingsHubPage(config: homeSettingsConfig),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fond personnalisé'));
    await tester.pumpAndSettle();
    expect(find.byType(BackgroundCustomizationPage), findsOneWidget);
  });
}
