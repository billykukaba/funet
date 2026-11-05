import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/funet_live_nav_icon.dart';
import 'package:funet/features/flow/presentation/widgets/flow_sub_feature_bar.dart';

void main() {
  testWidgets('FunetLiveNavIcon size is stable between states', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: Row(
            children: [
              FunetLiveNavIcon(active: false, size: 27),
              FunetLiveNavIcon(active: true, size: 27),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final icons = tester.widgetList<FunetLiveNavIcon>(
      find.byType(FunetLiveNavIcon),
    );
    expect(icons.length, 2);
    expect(icons.every((i) => i.size == 27), isTrue);

    final sizes = tester.getSize(find.byType(FunetLiveNavIcon).first);
    final sizesActive = tester.getSize(find.byType(FunetLiveNavIcon).last);
    expect(sizes, const Size(27, 27));
    expect(sizesActive, sizes);
  });

  testWidgets('Flow Live tab swaps FunetLiveNavIcon active color only', (
    tester,
  ) async {
    var active = FlowSubFeature.pourToi;

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return FlowSubFeatureBar(
                active: active,
                onChanged: (v) => setState(() => active = v),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    FunetLiveNavIcon icon() =>
        tester.widget<FunetLiveNavIcon>(find.byType(FunetLiveNavIcon));

    expect(icon().active, isFalse);
    expect(icon().size, 27);
    expect(find.text('Lives'), findsOneWidget);

    final inactiveSize = tester.getSize(find.byType(FunetLiveNavIcon));
    await tester.tap(find.text('Lives'));
    await tester.pumpAndSettle();

    expect(icon().active, isTrue);
    expect(tester.getSize(find.byType(FunetLiveNavIcon)), inactiveSize);
    expect(active, FlowSubFeature.live);

    // Couleurs officielles utilisées par le painter.
    expect(FunetColors.primary, const Color(0xFF19A9FF));
    expect(FunetColors.textPrimary, const Color(0xFFF5F9FC));
  });
}
