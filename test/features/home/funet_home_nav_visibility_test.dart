import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/navigation/funet_bottom_bar_visibility.dart';
import 'package:funet/core/navigation/funet_scroll_nav_listener.dart';
import 'package:funet/features/flow/presentation/flow_page.dart';
import 'package:funet/features/root/presentation/widgets/glass_main_navigation_bar.dart';

void main() {
  final bar = FunetBottomBarVisibility.instance;

  setUp(() {
    bar.debugResetForHomeScrollTests();
  });

  testWidgets('Home ouvert — six destinations visibles', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: Scaffold(
          bottomNavigationBar: GlassMainNavigationBar(
            selectedIndex: 0,
            onDestinationSelected: (_) {},
          ),
        ),
      ),
    );

    expect(bar.isVisible, isTrue);
    for (final label in [
      'Accueil',
      'Flow',
      'Découvrir',
      'Messages',
      'Fusion',
      'Moi',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('Flow monté sous Home ne masque pas les icônes', (tester) async {
    bar.resetForTab(0);
    await tester.pumpWidget(const MaterialApp(home: FlowPage()));
    await tester.pump();

    expect(bar.flowTabActive, isFalse);
    expect(bar.immersiveFeed, isFalse);
    expect(bar.isVisible, isTrue);
  });

  testWidgets('onglet Flow — immersion conservée', (tester) async {
    bar.resetForTab(1);
    await tester.pumpWidget(const MaterialApp(home: FlowPage()));
    await tester.pump();

    expect(bar.flowTabActive, isTrue);
    expect(bar.immersiveFeed, isTrue);
    expect(bar.isVisible, isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(bar.immersiveFeed, isFalse);
    expect(bar.isVisible, isTrue);
  });

  testWidgets('défilement Home — masque, réaffiche, sommet, bruit', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FunetScrollNavListener(
            enabled: true,
            child: ListView.builder(
              controller: controller,
              itemExtent: 80,
              itemCount: 40,
              itemBuilder: (_, index) => Text('ligne-$index'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(bar.isVisible, isTrue);
    final viewport = controller.position.viewportDimension;

    await tester.drag(find.byType(ListView), const Offset(0, -10));
    await tester.pump();
    expect(bar.isVisible, isTrue);

    await tester.drag(find.byType(ListView), const Offset(0, -120));
    await tester.pump();
    expect(bar.isVisible, isFalse);
    final hiddenPixels = controller.position.pixels;
    expect(controller.position.viewportDimension, viewport);

    await tester.pump(const Duration(milliseconds: 300));
    expect(controller.position.pixels, closeTo(hiddenPixels, 1));
    expect(controller.position.viewportDimension, viewport);

    await tester.drag(find.byType(ListView), const Offset(0, 160));
    await tester.pump();
    expect(bar.isVisible, isTrue);

    await tester.drag(find.byType(ListView), const Offset(0, -120));
    await tester.pump();
    expect(bar.isVisible, isFalse);
    controller.jumpTo(0);
    await tester.pump();
    expect(bar.isVisible, isTrue);
    expect(controller.position.pixels, 0);
    expect(controller.position.viewportDimension, viewport);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(bar.isVisible, isTrue);
  });
}
