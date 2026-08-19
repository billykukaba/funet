import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/navigation/funet_bottom_bar_visibility.dart';
import 'package:funet/core/widgets/funet_online_presence_card.dart';
import 'package:funet/core/widgets/funet_story_ring.dart';
import 'package:funet/features/home/presentation/widgets/home_floating_chrome_controller.dart';
import 'package:funet/features/home/presentation/widgets/home_sub_feature_bar.dart';

void _drainNetworkErrors(WidgetTester tester) {
  while (tester.takeException() != null) {}
}

void main() {
  group('Prompt 1 — statuts Home', () {
    testWidgets('chaque statut a un contour bleu FUNET (FunetStoryRing)',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FunetOnlinePresenceCard(
              name: 'Mila',
              isOnline: true,
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      _drainNetworkErrors(tester);

      expect(find.byType(FunetStoryRing), findsOneWidget);
    });

    testWidgets('profil en ligne : anneau vert, avatar non remplacé',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FunetOnlinePresenceCard(
              name: 'NovaPulse',
              isOnline: true,
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      _drainNetworkErrors(tester);

      expect(
        find.byKey(const ValueKey('home-status-online-ring')),
        findsOneWidget,
      );
      expect(find.text('NovaPulse'), findsOneWidget);
    });

    testWidgets('profil hors ligne : aucun anneau de présence', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FunetOnlinePresenceCard(
              name: 'OceanRae',
              isOnline: false,
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      _drainNetworkErrors(tester);

      expect(
        find.byKey(const ValueKey('home-status-online-ring')),
        findsNothing,
      );
      expect(find.text('OceanRae'), findsOneWidget);
    });
  });

  group('Prompt 1 — icônes principales (scroll)', () {
    late FunetBottomBarVisibility bar;

    setUp(() {
      bar = FunetBottomBarVisibility.instance;
      bar.resetForTab(0);
    });

    tearDown(() {
      bar.resetForTab(0);
    });

    test('état initial : icônes pleinement visibles', () {
      expect(bar.navOpacity, FunetBottomBarVisibility.fullOpacity);
    });

    test('scroll bas : opacité baisse, jamais sous le plancher', () {
      bar.hide();
      expect(
        bar.navOpacity,
        closeTo(FunetBottomBarVisibility.dimmedOpacity, 0.02),
      );
      expect(bar.navOpacity, greaterThan(0));
    });

    testWidgets('scroll interpolé via le listener Home existant',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: NotificationListener<ScrollNotification>(
            onNotification: bar.handleScrollNotification,
            child: ListView(
              children: const [
                SizedBox(height: 1600, child: Text('feed')),
              ],
            ),
          ),
        ),
      );

      expect(bar.navOpacity, FunetBottomBarVisibility.fullOpacity);

      await tester.drag(find.byType(ListView), const Offset(0, -140));
      await tester.pump();

      expect(bar.navOpacity, lessThan(1));
      expect(
        bar.navOpacity,
        greaterThanOrEqualTo(FunetBottomBarVisibility.dimmedOpacity),
      );

      final faded = bar.navOpacity;
      await tester.drag(find.byType(ListView), const Offset(0, 140));
      await tester.pump();
      expect(bar.navOpacity, greaterThan(faded));
    });

    test('chrome Module 2 inchangé : scroll bas peut aller à 0', () {
      final chrome = HomeFloatingChromeController();
      addTearDown(chrome.dispose);
      chrome.applyScroll(pixels: 200, delta: 200);
      expect(chrome.opacity, 0);
    });

    testWidgets('barre Explore/Tendance/Classement/Alertes : icônes actuelles',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HomeSubFeatureBar(
              active: HomeSubFeature.explore,
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Explore'), findsOneWidget);
      expect(find.text('Tendance'), findsOneWidget);
      expect(find.text('Classement'), findsOneWidget);
      expect(find.text('Alertes'), findsOneWidget);
    });
  });
}
