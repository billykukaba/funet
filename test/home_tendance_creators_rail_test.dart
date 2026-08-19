import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_creators_rail.dart';
import 'package:funet/features/home/presentation/widgets/home_feed_composer.dart';
import 'package:funet/features/home/presentation/widgets/home_feed_recommendation_block.dart';

void main() {
  testWidgets('TendanceCreatorsRail renders Tendance creator cards',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TendanceCreatorsRail(padding: EdgeInsets.zero),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TendanceCreatorProgressCard), findsWidgets);
    expect(
      find.text(TendanceMockData.creators.first.displayName),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home creators reco uses TendanceCreatorsRail', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: HomeFeedRecommendationBlock(
              kind: HomeFeedRecoKind.creators,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TendanceCreatorsRail), findsOneWidget);
    expect(find.text('Créateurs en progression'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
