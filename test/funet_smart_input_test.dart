import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/widgets/funet_classic_mic_button.dart';
import 'package:funet/core/widgets/funet_smart_input.dart';
import 'package:funet/core/widgets/funet_voice_pulse.dart';
import 'package:funet/features/chat/presentation/omni/omni_conversation_models.dart';
import 'package:funet/features/chat/presentation/omni/omni_conversation_session.dart';
import 'package:funet/core/voice/omni_voice_preferences.dart';

void main() {
  testWidgets('champ vide affiche micro classique, texte affiche Envoyer',
      (tester) async {
    final controller = TextEditingController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FunetSmartInput(
            mode: FunetSmartInputMode.message,
            controller: controller,
            enableVoice: true,
            onSubmit: (_) {},
          ),
        ),
      ),
    );

    expect(find.byType(FunetClassicMicButton), findsOneWidget);
    expect(find.byTooltip('Envoyer'), findsNothing);

    await tester.enterText(find.byType(TextField), 'a');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Envoyer'), findsOneWidget);
    expect(find.byType(FunetClassicMicButton), findsNothing);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.pumpAndSettle();
    expect(find.byType(FunetClassicMicButton), findsOneWidget);
    expect(find.byTooltip('Envoyer'), findsNothing);

    await tester.enterText(find.byType(TextField), 'ok');
    await tester.pumpAndSettle();
    expect(find.byTooltip('Envoyer'), findsOneWidget);

    controller.clear();
    await tester.pumpAndSettle();
    expect(find.byType(FunetClassicMicButton), findsOneWidget);
  });

  testWidgets('Reduce Motion: AnimatedSwitcher durée zéro', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: FunetSmartInput(
              mode: FunetSmartInputMode.omni,
              onSubmit: (_) {},
            ),
          ),
        ),
      ),
    );
    expect(find.byType(FunetVoicePulseButton), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'x');
    await tester.pump();
    expect(find.byTooltip('Envoyer'), findsOneWidget);
  });

  test('session: tri récent, projets, corbeille, suppression sélective', () {
    final session = OmniConversationSession();
    session.addMessage(
      OmniChatMessage(
        id: 'u1',
        role: OmniMessageRole.user,
        text: 'Fondateurs de FUNET',
      ),
    );
    session.addMessage(
      OmniChatMessage(
        id: 'j1',
        role: OmniMessageRole.omni,
        text: 'Billy et Neville Kukaba',
        parentMessageId: 'u1',
      ),
    );

    expect(session.active.title, contains('Fondateurs'));

    final project = session.createProject(title: 'Design System FUNET');
    session.assignConversationToProject(session.active.id, project.id);
    expect(session.conversationsForProject(project.id), hasLength(1));

    session.softDeleteMessage('j1');
    expect(session.messages.any((m) => m.id == 'j1'), isFalse);
    expect(session.active.messages.any((m) => m.id == 'j1' && m.isDeleted),
        isTrue);

    final cid = session.active.id;
    session.moveConversationToTrash(cid);
    expect(session.trashConversations.any((c) => c.id == cid), isTrue);
    session.restoreConversation(cid);
    expect(session.conversations.any((c) => c.id == cid), isTrue);

    session.moveProjectToTrash(project.id, deleteLinkedConversations: false);
    expect(session.projects, isEmpty);
    expect(session.active.projectId, isNull);
  });

  test('préférences réponse vocale', () {
    final prefs = OmniVoicePreferences.instance;
    prefs.setReplyPreference(OmniVoiceReplyPreference.afterVoiceOnly);
    expect(prefs.shouldAutoSpeak(userSpoke: true), isTrue);
    expect(prefs.shouldAutoSpeak(userSpoke: false), isFalse);
    prefs.setReplyPreference(OmniVoiceReplyPreference.never);
    expect(prefs.shouldAutoSpeak(userSpoke: true), isFalse);
    prefs.setReplyPreference(OmniVoiceReplyPreference.afterVoiceOnly);
  });

  test('history buckets', () {
    final now = DateTime(2026, 7, 20, 12);
    expect(
      omniHistoryBucketFor(now, now),
      OmniHistoryBucket.today,
    );
    expect(
      omniHistoryBucketFor(now.subtract(const Duration(days: 1)), now),
      OmniHistoryBucket.yesterday,
    );
    expect(
      omniHistoryBucketFor(now.subtract(const Duration(days: 10)), now),
      OmniHistoryBucket.last30Days,
    );
  });
}
