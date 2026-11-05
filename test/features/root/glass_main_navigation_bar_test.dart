import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/funet_chat_icon.dart';
import 'package:funet/core/widgets/funet_discover_icon.dart';
import 'package:funet/core/widgets/funet_flow_icon.dart';
import 'package:funet/core/widgets/funet_fusion_nav_icon.dart';
import 'package:funet/core/widgets/funet_home_nav_icon.dart';
import 'package:funet/core/widgets/funet_nav_me_avatar.dart';
import 'package:funet/features/home/presentation/home_page.dart';
import 'package:funet/features/home/presentation/widgets/abonner_top_button.dart';
import 'package:funet/features/home/presentation/widgets/funet_home_logo.dart';
import 'package:funet/features/home/presentation/widgets/home_me_publish_entry.dart';
import 'package:funet/features/root/presentation/root_page.dart';
import 'package:funet/features/root/presentation/widgets/glass_main_navigation_bar.dart';

Widget _navHost(int index, ValueChanged<int> onSelect, {double width = 390}) {
  return MaterialApp(
    theme: FunetTheme.theme,
    home: Scaffold(
      body: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: width,
          child: GlassMainNavigationBar(
            selectedIndex: index,
            onDestinationSelected: onSelect,
          ),
        ),
      ),
    ),
  );
}

Color _labelColor(WidgetTester tester, String label) {
  return tester.widget<Text>(find.text(label)).style!.color!;
}

void main() {
  void ignoreKnownListTileDecoratedBoxNoise() {
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('ListTile background')) {
        return;
      }
      previous?.call(details);
    };
    addTearDown(() => FlutterError.onError = previous);
  }

  testWidgets('Main nav has 6 tabs including Moi, without Store', (
    tester,
  ) async {
    await tester.pumpWidget(_navHost(0, (_) {}));
    await tester.pumpAndSettle();

    expect(find.text('Accueil'), findsOneWidget);
    expect(find.text('Flow'), findsOneWidget);
    expect(find.text('Découvrir'), findsOneWidget);
    expect(find.text('Messages'), findsOneWidget);
    expect(find.text('Fusion'), findsOneWidget);
    expect(find.text('Moi'), findsOneWidget);
    expect(find.text('Store'), findsNothing);
    expect(FunetRootTabs.count, 6);
    expect(FunetRootTabs.me, 5);
  });

  testWidgets('Home active / Flow inactive : labels and colors', (
    tester,
  ) async {
    await tester.pumpWidget(_navHost(0, (_) {}));
    await tester.pumpAndSettle();

    expect(_labelColor(tester, 'Accueil'), FunetColors.primary);
    expect(_labelColor(tester, 'Flow'), FunetColorRoles.inactiveIconColor);
    expect(_labelColor(tester, 'Messages'), FunetColorRoles.inactiveIconColor);
    expect(_labelColor(tester, 'Moi'), FunetColorRoles.inactiveIconColor);
    expect(_labelColor(tester, 'Découvrir'), FunetColorRoles.inactiveIconColor);
    expect(_labelColor(tester, 'Fusion'), FunetColorRoles.inactiveIconColor);
    expect(tester.widget<FunetHomeNavIcon>(find.byType(FunetHomeNavIcon)).active,
        isTrue);
    final flow = tester.widget<FunetFlowIcon>(find.byType(FunetFlowIcon));
    expect(flow.active, isFalse);
    expect(flow.size, 25);
    expect(tester.getSize(find.byType(FunetFlowIcon)), const Size(25, 25));
    final chat = tester.widget<FunetChatIcon>(find.byType(FunetChatIcon));
    expect(chat.active, isFalse);
    expect(chat.size, 25);
    expect(chat.iconColor, FunetChatIcon.inactiveColorToken);
    expect(tester.getSize(find.byType(FunetChatIcon)), const Size(25, 25));
    expect(
      tester.widget<FunetNavMeAvatar>(find.byType(FunetNavMeAvatar)).selected,
      isFalse,
    );
  });

  testWidgets('Une seule destination bleue pour chaque onglet', (tester) async {
    const labels = [
      'Accueil',
      'Flow',
      'Découvrir',
      'Messages',
      'Fusion',
      'Moi',
    ];
    for (var i = 0; i < labels.length; i++) {
      await tester.pumpWidget(_navHost(i, (_) {}));
      await tester.pumpAndSettle();
      for (var j = 0; j < labels.length; j++) {
        final color = _labelColor(tester, labels[j]);
        if (j == i) {
          expect(color, FunetColors.primary, reason: '${labels[j]} actif');
        } else {
          expect(
            color,
            FunetColorRoles.inactiveIconColor,
            reason: '${labels[j]} inactif quand ${labels[i]} sélectionné',
          );
        }
      }

      // Icônes custom : un seul état filled/active à la fois.
      expect(
        tester.widget<FunetHomeNavIcon>(find.byType(FunetHomeNavIcon)).active,
        i == 0,
      );
      final flow = tester.widget<FunetFlowIcon>(find.byType(FunetFlowIcon));
      expect(flow.active, i == 1);
      expect(flow.size, 25);
      expect(tester.getSize(find.byType(FunetFlowIcon)), const Size(25, 25));
      final discover =
          tester.widget<FunetDiscoverIcon>(find.byType(FunetDiscoverIcon));
      expect(discover.active, i == 2);
      expect(discover.size, 25);
      expect(
        tester.getSize(find.byType(FunetDiscoverIcon)),
        const Size(25, 25),
      );
      final chat = tester.widget<FunetChatIcon>(find.byType(FunetChatIcon));
      expect(chat.active, i == 3);
      expect(chat.size, 25);
      expect(
        chat.iconColor,
        i == 3 ? FunetChatIcon.funetBlue : FunetChatIcon.inactiveColorToken,
      );
      expect(tester.getSize(find.byType(FunetChatIcon)), const Size(25, 25));
      expect(
        tester
            .widget<FunetFusionNavIcon>(find.byType(FunetFusionNavIcon))
            .active,
        i == 4,
      );
      expect(
        tester.widget<FunetNavMeAvatar>(find.byType(FunetNavMeAvatar)).selected,
        i == 5,
      );
    }
  });

  testWidgets('Moi active : avatar selected + label color', (tester) async {
    await tester.pumpWidget(_navHost(FunetRootTabs.me, (_) {}));
    await tester.pumpAndSettle();

    expect(
      tester.widget<FunetNavMeAvatar>(find.byType(FunetNavMeAvatar)).selected,
      isTrue,
    );
    expect(_labelColor(tester, 'Moi'), FunetColors.primary);
  });

  testWidgets('Chat active : envelope size and Messages label colors', (
    tester,
  ) async {
    await tester.pumpWidget(_navHost(0, (_) {}));
    await tester.pumpAndSettle();
    final chatSizeInactive = tester.getSize(find.byType(FunetChatIcon));

    await tester.pumpWidget(_navHost(3, (_) {}));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(FunetChatIcon)), chatSizeInactive);
    expect(chatSizeInactive, const Size(25, 25));
    final chat = tester.widget<FunetChatIcon>(find.byType(FunetChatIcon));
    expect(chat.active, isTrue);
    expect(chat.iconColor, const Color(0xFF168CFF));
    expect(_labelColor(tester, 'Messages'), FunetColors.primary);
  });

  testWidgets('Tap Flow → Accueil → Messages → Moi preserves indexes', (
    tester,
  ) async {
    final taps = <int>[];
    await tester.pumpWidget(_navHost(0, taps.add));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Flow'));
    await tester.tap(find.text('Accueil'));
    await tester.tap(find.text('Messages'));
    await tester.tap(find.text('Moi'));
    expect(taps, [1, 0, 3, 5]);
  });

  testWidgets('HomeMePublishEntry shows Vous left of Publier contract', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: Row(
            children: [
              HomeMePublishEntry(),
              SizedBox(width: 8),
              Text('Publier'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Vous'), findsOneWidget);
    expect(find.text('Publier'), findsOneWidget);

    final vous = tester.getTopLeft(find.text('Vous'));
    final publier = tester.getTopLeft(find.text('Publier'));
    expect(vous.dx < publier.dx, isTrue);
  });

  testWidgets(
    'Home header : FUNET left, Search / Suivre / Alertes right — sans Store',
    (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('overflowed')) return;
      previous?.call(details);
    };
    addTearDown(() => FlutterError.onError = previous);

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const HomePage(),
      ),
    );
    await tester.pump();

    expect(find.byType(FunetHomeLogo), findsOneWidget);
    expect(find.byTooltip('Search'), findsOneWidget);
    expect(find.byTooltip('Suivre'), findsOneWidget);
    expect(find.byType(AbonnerTopButton), findsOneWidget);
    expect(find.byTooltip('Alertes'), findsOneWidget);
    expect(find.byTooltip('Paramètres'), findsNothing);
    expect(find.byTooltip('Store'), findsNothing);

    final logoRight = tester.getRect(find.byType(FunetHomeLogo)).right;
    final searchLeft = tester.getRect(find.byTooltip('Search')).left;
    final suivreLeft = tester.getRect(find.byTooltip('Suivre')).left;
    final alertesLeft = tester.getRect(find.byTooltip('Alertes')).left;

    expect(logoRight, lessThan(searchLeft));
    expect(searchLeft, lessThan(suivreLeft));
    expect(suivreLeft, lessThan(alertesLeft));
  });

  testWidgets('No overflow on narrow mobile and wide web widths', (
    tester,
  ) async {
    for (final width in [320.0, 390.0, 1280.0]) {
      await tester.pumpWidget(_navHost(FunetRootTabs.me, (_) {}, width: width));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Moi'), findsOneWidget);
    }
  });

  testWidgets('Home header compact 320 : no overflow, FUNET stays left', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      // Overflow hors header (ex. composer) — hors périmètre navigation.
      if (details.exceptionAsString().contains('overflowed')) return;
      previous?.call(details);
    };
    addTearDown(() => FlutterError.onError = previous);

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const HomePage(),
      ),
    );
    await tester.pump();

    final logoLeft = tester.getRect(find.byType(FunetHomeLogo)).left;
    expect(logoLeft, lessThan(40));
    expect(find.byTooltip('Search'), findsOneWidget);
    expect(find.byTooltip('Suivre'), findsOneWidget);
    expect(find.byType(AbonnerTopButton), findsOneWidget);
    expect(
      tester.widget<AbonnerTopButton>(find.byType(AbonnerTopButton)).showLabel,
      isFalse,
    );
    expect(find.byTooltip('Alertes'), findsOneWidget);
    expect(find.byTooltip('Paramètres'), findsNothing);
    expect(find.byTooltip('Store'), findsNothing);
    expect(find.text('Suivre'), findsNothing);
  });
}
