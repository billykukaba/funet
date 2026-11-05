import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/settings/data/store_settings_data.dart';
import 'package:funet/core/settings/funet_setting_detail_page.dart';
import 'package:funet/core/settings/funet_settings_design.dart';
import 'package:funet/features/store/presentation/store_page.dart';

void main() {
  test('Support & aide reste en data ; 3 options distinctes', () {
    final support = storeSettingsSections
        .expand((s) => s.items)
        .firstWhere((i) => i.label == 'Support & aide');
    expect(
      support.options.map((o) => o.label).toList(),
      ['FAQ', 'Contacter le support', 'Signaler un problème'],
    );
  });

  test('Paramètres du compte : plus de Sessions actives (Phase C)', () {
    final account = storeSettingsSections
        .expand((s) => s.items)
        .firstWhere((i) => i.label == 'Paramètres du compte');
    expect(
      account.options.any((o) => o.label == 'Sessions actives'),
      isFalse,
    );
    expect(
      account.options.map((o) => o.label).toList(),
      ['Modifier le profil', 'Changer le mot de passe'],
    );
  });

  testWidgets(
    'centre Paramètres : aide sans doublon Support ; une seule Sessions',
    (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 4200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: FunetTheme.theme, home: const StorePage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('FAQ'), findsOneWidget);
    expect(find.text('Contacter le support'), findsOneWidget);
    expect(find.text('Signaler un problème'), findsOneWidget);
    expect(find.text('Support & aide'), findsNothing);

    expect(find.text('Sessions actives'), findsOneWidget);

    expect(find.byType(FunetSettingsSection), findsNWidgets(3));
    expect(find.byType(Divider), findsNothing);
    for (final section in tester.widgetList<FunetSettingsSection>(
      find.byType(FunetSettingsSection),
    )) {
      expect(section.showDividers, isFalse);
    }
  });

  testWidgets(
    'Paramètres du compte n’expose plus Sessions ; bloc Connexion oui',
    (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 4200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: FunetTheme.theme, home: const StorePage()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Paramètres du compte'));
    await tester.pumpAndSettle();
    expect(find.byType(FunetSettingDetailPage), findsOneWidget);
    expect(find.text('Sessions actives'), findsNothing);
    expect(find.text('Modifier le profil'), findsOneWidget);
    expect(find.text('Changer le mot de passe'), findsOneWidget);

    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sessions actives'));
    await tester.pumpAndSettle();
    expect(find.byType(FunetSettingDetailPage), findsOneWidget);
    expect(find.text('Cet appareil'), findsOneWidget);
    expect(find.text('Autres appareils'), findsOneWidget);
  });

  testWidgets('FAQ / Contacter / Signaler : destinations conservées',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 4200));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(theme: FunetTheme.theme, home: const StorePage()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('FAQ'));
    await tester.pumpAndSettle();
    expect(find.byType(FunetSettingDetailPage), findsOneWidget);
    expect(find.text('FAQ'), findsWidgets);
    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Contacter le support'));
    await tester.pumpAndSettle();
    expect(find.byType(FunetSettingDetailPage), findsOneWidget);
    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Signaler un problème'));
    await tester.pumpAndSettle();
    expect(find.byType(FunetSettingDetailPage), findsOneWidget);
  });
}
