import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/widgets/funet_selected_icon_ring.dart';
import 'package:funet/core/widgets/funet_reaction_system.dart';
import 'package:funet/core/widgets/funet_trend_reaction_bar.dart';
import 'package:funet/core/widgets/funet_typing_dots.dart';
import 'package:funet/features/chat/presentation/widgets/chat_typing_indicator.dart';
import 'package:funet/features/chat/presentation/widgets/omni_thinking_indicator.dart';

void main() {
  testWidgets('FunetSelectedIconRing has no BoxShadow glow', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FunetSelectedIconRing(
            child: Icon(Icons.home),
          ),
        ),
      ),
    );
    final container = tester.widget<AnimatedContainer>(
      find.byType(AnimatedContainer),
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.boxShadow, isNull);
    expect(decoration.border, isNotNull);
    expect(decoration.color, FunetColorRoles.activeNavFill);
  });

  testWidgets('FunetTrendReactionBar shows four reactions', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FunetTrendReactionBar(
            likeCount: 10,
            commentCount: 2,
            shareCount: 3,
            downloadCount: 4,
          ),
        ),
      ),
    );
    expect(find.byType(FunetReactionButton), findsNWidgets(4));
    expect(find.text('10'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('ChatTypingIndicator labels single and group', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ChatTypingIndicator(
            participants: [
              ChatActivityParticipant(displayName: 'Neville'),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Neville écrit…'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ChatTypingIndicator(
            participants: [
              ChatActivityParticipant(displayName: 'Billy'),
              ChatActivityParticipant(displayName: 'Neville'),
              ChatActivityParticipant(displayName: 'Aiko'),
            ],
          ),
        ),
      ),
    );
    expect(find.text('3 personnes écrivent…'), findsOneWidget);
  });

  testWidgets('OmniThinkingIndicator phases', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: OmniThinkingIndicator(
            phase: OmniGenerationPhase.thinking,
          ),
        ),
      ),
    );
    expect(find.textContaining('réfléchit'), findsOneWidget);
  });

  testWidgets('FunetTypingDots builds', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: FunetTypingDots()),
      ),
    );
    expect(find.byType(FunetTypingDots), findsOneWidget);
  });
}
