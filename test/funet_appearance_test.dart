import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/theme/funet_appearance.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_palette.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    FunetAppearance.debugReset(storage: FunetMemoryAppearanceStorage());
  });

  tearDown(() {
    FunetAppearance.debugReset(storage: FunetMemoryAppearanceStorage());
  });

  test('Scénario A — première utilisation applique Light Luxury', () async {
    final storage = FunetMemoryAppearanceStorage();
    final appearance = FunetAppearance(storage: storage);
    await appearance.hydrate();
    expect(appearance.mode, FunetAppearanceMode.light);
    expect(appearance.isDark, isFalse);
    expect(appearance.themeMode, ThemeMode.light);
    expect(appearance.palette.brightness, Brightness.light);
    expect(storage.value, isNull);
  });

  test('Scénario B — activer Midnight Luxury enregistre DARK', () async {
    final storage = FunetMemoryAppearanceStorage();
    final appearance = FunetAppearance(storage: storage);
    await appearance.hydrate();
    await appearance.setDark(true);
    expect(appearance.mode, FunetAppearanceMode.dark);
    expect(storage.value, FunetAppearanceMode.dark);
  });

  test('Scénario C — redémarrage restaure DARK', () async {
    final storage = FunetMemoryAppearanceStorage()
      ..value = FunetAppearanceMode.dark;
    final restarted = FunetAppearance(storage: storage);
    expect(restarted.mode, FunetAppearanceMode.light);
    await restarted.hydrate();
    expect(restarted.mode, FunetAppearanceMode.dark);
    expect(restarted.themeMode, ThemeMode.dark);
  });

  test('Scénarios D & E — déconnexion / reconnexion ne touchent pas le thème',
      () async {
    final storage = FunetMemoryAppearanceStorage();
    final appearance = FunetAppearance(storage: storage);
    await appearance.setMode(FunetAppearanceMode.dark);

    // Simulation déconnexion : aucun clear du stockage apparence.
    expect(storage.value, FunetAppearanceMode.dark);

    final afterRelogin = FunetAppearance(storage: storage);
    await afterRelogin.hydrate();
    expect(afterRelogin.mode, FunetAppearanceMode.dark);
  });

  test('Scénario F — retour Light Luxury persisté', () async {
    final storage = FunetMemoryAppearanceStorage();
    final appearance = FunetAppearance(storage: storage);
    await appearance.setDark(true);
    await appearance.setDark(false);
    expect(storage.value, FunetAppearanceMode.light);

    final restarted = FunetAppearance(storage: storage);
    await restarted.hydrate();
    expect(restarted.mode, FunetAppearanceMode.light);
  });

  test('clé de persistance indépendante du compte', () {
    expect(
      FunetSharedPreferencesAppearanceStorage.storageKey,
      'funet.appearance.mode',
    );
    expect(
      FunetSharedPreferencesAppearanceStorage.storageKey.contains('user'),
      isFalse,
    );
  });

  test('palettes officielles distinctes, même accent FUNET Blue', () {
    expect(FunetPalette.light.background, isNot(FunetPalette.midnight.background));
    expect(FunetPalette.light.textPrimary, isNot(FunetPalette.midnight.textPrimary));
    expect(FunetPalette.light.accent, FunetPalette.midnight.accent);
    expect(FunetPalette.light.publicationSurface.computeLuminance(),
        greaterThan(0.8));
    expect(FunetPalette.midnight.background.computeLuminance(), lessThan(0.05));
  });

  test('FunetColorRoles suit FunetAppearance', () async {
    FunetAppearance.debugReset(storage: FunetMemoryAppearanceStorage());
    expect(FunetColorRoles.textPrimary, FunetPalette.light.textPrimary);
    await FunetAppearance.instance.setDark(true);
    expect(FunetColorRoles.textPrimary, FunetPalette.midnight.textPrimary);
    expect(FunetColorRoles.primaryAction, FunetPalette.light.accent);
  });

  testWidgets('MaterialApp Light / Dark exposent FunetPalette', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.lightTheme,
        darkTheme: FunetTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: Builder(
          builder: (context) {
            expect(FunetPalette.of(context).isDark, isFalse);
            expect(Theme.of(context).brightness, Brightness.light);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('dark-theme'),
        theme: FunetTheme.lightTheme,
        darkTheme: FunetTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: Builder(
          builder: (context) {
            expect(FunetPalette.of(context).isDark, isTrue);
            expect(Theme.of(context).brightness, Brightness.dark);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
  });
}
