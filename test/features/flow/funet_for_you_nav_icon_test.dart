import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/funet_for_you_nav_icon.dart';
import 'package:funet/features/flow/presentation/widgets/flow_sub_feature_bar.dart';

void main() {
  testWidgets('FunetForYouNavIcon size is stable between states', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: const Scaffold(
          body: Row(
            children: [
              FunetForYouNavIcon(active: false, size: 28),
              FunetForYouNavIcon(active: true, size: 28),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final icons = tester
        .widgetList<FunetForYouNavIcon>(find.byType(FunetForYouNavIcon))
        .toList();
    expect(icons.length, 2);
    expect(icons.every((i) => i.size == 28), isTrue);
    expect(
      tester.getSize(find.byType(FunetForYouNavIcon).first),
      tester.getSize(find.byType(FunetForYouNavIcon).last),
    );
    expect(
      tester.getSize(find.byType(FunetForYouNavIcon).first),
      const Size(28, 28),
    );
  });

  testWidgets('Pour toi tab toggles FunetForYouNavIcon without geometry change', (
    tester,
  ) async {
    var active = FlowSubFeature.live;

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

    FunetForYouNavIcon icon() => tester.widget<FunetForYouNavIcon>(
          find.byType(FunetForYouNavIcon),
        );

    expect(find.text('Pour toi'), findsOneWidget);
    expect(icon().active, isFalse);
    expect(icon().size, 28);

    final inactiveSize = tester.getSize(find.byType(FunetForYouNavIcon));
    final labelColorInactive =
        tester.widget<Text>(find.text('Pour toi')).style!.color;
    final iconCenter = tester.getCenter(find.byType(FunetForYouNavIcon));
    final labelCenter = tester.getCenter(find.text('Pour toi'));
    // Label sous l’icône, centré.
    expect(labelCenter.dy > iconCenter.dy, isTrue);
    expect((labelCenter.dx - iconCenter.dx).abs() < 1.0, isTrue);

    await tester.tap(find.text('Pour toi'));
    await tester.pumpAndSettle();

    expect(active, FlowSubFeature.pourToi);
    expect(icon().active, isTrue);
    expect(tester.getSize(find.byType(FunetForYouNavIcon)), inactiveSize);
    expect(
      tester.widget<Text>(find.text('Pour toi')).style!.color,
      FunetColors.primary,
    );
    expect(labelColorInactive, FunetColors.textPrimary);

    await tester.tap(find.text('Lives'));
    await tester.pumpAndSettle();
    expect(active, FlowSubFeature.live);
    expect(icon().active, isFalse);
  });
}
