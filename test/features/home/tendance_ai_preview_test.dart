import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/widgets/funet_reaction_system.dart';
import 'package:funet/core/widgets/funet_trend_reaction_bar.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_ai_preview_sheet.dart';
import 'package:funet/omni/agents/social/content_preview_client.dart';

void main() {
  group('Tendance réactions', () {
    testWidgets('icônes à FunetIconSizes.normal (24)', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FunetTrendReactionBar(
              likeCount: 12,
              commentCount: 3,
              shareCount: 1,
              downloadCount: 4,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final buttons = tester.widgetList<FunetReactionButton>(
        find.byType(FunetReactionButton),
      );
      expect(buttons.length, 4);
      for (final button in buttons) {
        expect(button.iconSize, FunetIconSizes.normal);
        expect(button.outlinedCircle, isFalse);
      }
    });

    testWidgets('like toggle fonctionne', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FunetTrendReactionBar(likeCount: 10),
          ),
        ),
      );
      await tester.tap(find.byIcon(Icons.favorite_border_rounded).first);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.favorite_rounded), findsWidgets);
    });
  });

  group('Content preview local', () {
    test('analyze produit résumé + origine non déterminée', () async {
      const client = ContentPreviewClient(baseUrl: 'http://127.0.0.1:9');
      final result = await client.analyze(
        const PublicationContentContext(
          publicationId: 'p1',
          contentType: 'photo',
          caption: 'Vue mer',
          authorName: 'SkyRift',
          authorId: 'sky',
        ),
      );
      expect(result.hasError, isFalse);
      expect(result.summary, contains('Vue mer'));
      expect(result.sourceContext, 'Origine non déterminée');
      expect(result.conversationContextId, isNotEmpty);

      final answer = await client.followUp(
        conversationContextId: result.conversationContextId,
        question: 'Qui est cette personne ?',
      );
      expect(answer, contains('SkyRift'));
    });

    test('contenu incomplet sans légende', () async {
      const client = ContentPreviewClient(baseUrl: 'http://127.0.0.1:9');
      final result = await client.analyze(
        const PublicationContentContext(
          publicationId: 'p2',
          contentType: 'video',
          caption: '',
          authorName: 'Neville',
        ),
      );
      expect(result.uncertainty, isNotEmpty);
    });
  });

  group('Aperçu IA UI', () {
    testWidgets('ouvre le sheet et affiche résumé', (tester) async {
      final pubs = TendanceMockData.publicationsFor(
        TendanceMockData.topics.first.id,
      );
      expect(pubs, isNotEmpty);
      final pub = pubs.first;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showTendanceAiPreview(context, pub),
                child: const Text('open-ai'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open-ai'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();

      expect(find.text('Aperçu IA'), findsOneWidget);
      expect(find.textContaining('Discussion sur cette publication'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
