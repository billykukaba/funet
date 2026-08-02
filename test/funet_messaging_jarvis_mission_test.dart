import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/messaging_access.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/social/relationship_models.dart';
import 'package:funet/core/widgets/funet_smart_input.dart';
import 'package:funet/core/widgets/funet_voice_pulse.dart';
import 'package:funet/features/chat/presentation/jarvis/jarvis_conversation_models.dart';
import 'package:funet/features/chat/presentation/jarvis/jarvis_conversation_session.dart';
import 'package:funet/features/chat/presentation/jarvis_chat_page.dart';

UserProfile _profile({
  required String id,
  String displayName = 'User',
  MessagingPrivacy messagingPrivacy = MessagingPrivacy.public,
}) {
  return UserProfile(
    id: id,
    username: id,
    displayName: displayName,
    bio: 'bio',
    profilePicture: 'https://picsum.photos/seed/$id/40',
    coverImage: 'https://picsum.photos/seed/$id-c/80',
    followersCount: 10,
    likesCount: 1,
    country: 'SL',
    city: 'Freetown',
    online: true,
    messagingPrivacy: messagingPrivacy,
    achievements: const [],
    subscriptionType: SubscriptionType.free,
    createdAt: DateTime.utc(2025, 1, 1),
  );
}

void main() {
  group('Messagerie — exclusivité', () {
    test('impossible d’avoir public et secure actifs simultanément', () {
      final s = MessagingSettings(userId: 't1');
      expect(s.isPublicMessaging, isTrue);
      expect(s.isSecureMessaging, isFalse);
      s.setMode(MessagingPrivacyMode.secure);
      expect(s.isPublicMessaging, isFalse);
      expect(s.isSecureMessaging, isTrue);
      expect(
        s.mode == MessagingPrivacyMode.public &&
            s.mode == MessagingPrivacyMode.secure,
        isFalse,
      );
    });

    test('activer public désactive secure', () {
      final s = MessagingSettings(userId: 't2')
        ..setMode(MessagingPrivacyMode.secure);
      s.setMode(MessagingPrivacyMode.public);
      expect(s.mode, MessagingPrivacyMode.public);
      expect(s.isSecureMessaging, isFalse);
    });

    test('activer secure désactive public', () {
      final s = MessagingSettings(userId: 't3');
      s.setMode(MessagingPrivacyMode.secure);
      expect(s.mode, MessagingPrivacyMode.secure);
      expect(s.isPublicMessaging, isFalse);
    });

    test('profil public reste public après activation secure', () {
      final s = MessagingSettings(userId: 't4')
        ..accountPrivacy = AccountPrivacyMode.public
        ..setMode(MessagingPrivacyMode.secure);
      expect(s.accountPrivacy, AccountPrivacyMode.public);
      expect(s.mode, MessagingPrivacyMode.secure);
    });
  });

  group('Messagerie — bouton Message & invitations', () {
    test('abonnement fonctionne avec messagerie secure (indépendant)',
        () async {
      final repo = LocalRelationshipRepository.instance;
      final rel = await repo.follow('viewer-sec', 'owner-sec');
      expect(rel.isFollowing, isTrue);
      expect(rel.isFriend, isFalse);
    });

    test('bouton Message masqué pour utilisateur non autorisé (secure)', () {
      final show = canShowMessageButton(
        viewerId: 'stranger',
        profileOwnerId: 'owner',
        messagingMode: MessagingPrivacyMode.secure,
        relationship: RelationshipState.none,
        isAuthorizedSecureContact: false,
      );
      expect(show, isFalse);
    });

    test('bouton Message visible pour contact autorisé (secure)', () {
      final show = canShowMessageButton(
        viewerId: 'friend',
        profileOwnerId: 'owner',
        messagingMode: MessagingPrivacyMode.secure,
        relationship: RelationshipState.friend,
        isAuthorizedSecureContact: true,
      );
      expect(show, isTrue);
    });

    test('bouton Message masqué vers soi-même', () {
      expect(
        canShowMessageButton(
          viewerId: 'me',
          profileOwnerId: 'me',
          messagingMode: MessagingPrivacyMode.public,
          relationship: RelationshipState.none,
          isAuthorizedSecureContact: false,
        ),
        isFalse,
      );
    });

    test('aucune invitation publique en mode secure', () async {
      final viewer = _profile(id: 'v-no-invite');
      final owner = _profile(
        id: 'o-secure',
        messagingPrivacy: MessagingPrivacy.secure,
      );
      final before =
          LocalMessageInvitationRepository.instance.pendingFor(owner.id).length;
      final result = await openMessageFlow(viewer: viewer, profileOwner: owner);
      expect(result, MessageOpenResult.denied);
      expect(
        LocalMessageInvitationRepository.instance.pendingFor(owner.id).length,
        before,
      );
    });

    test('invitation disponible en mode public', () async {
      final viewer = MockData.currentUser;
      final owner = _profile(
        id: 'o-public-${DateTime.now().microsecondsSinceEpoch}',
        messagingPrivacy: MessagingPrivacy.public,
      );
      final result = await openMessageFlow(viewer: viewer, profileOwner: owner);
      expect(
        result == MessageOpenResult.invitationCreated ||
            result == MessageOpenResult.invitationRejected,
        isTrue,
      );
      if (result == MessageOpenResult.invitationCreated) {
        expect(
          LocalMessageInvitationRepository.instance
              .pendingFor(owner.id)
              .any((i) => i.senderId == viewer.id),
          isTrue,
        );
      }
    });

    test('invitation absente de Chat avant acceptation', () {
      final invites =
          LocalMessageInvitationRepository.instance.pendingFor('me');
      final conv = LocalConversationRepository.instance.acceptedConversations();
      expect(
        conv.any((c) => invites.any((i) => i.senderId == c.peerId)),
        isFalse,
      );
    });

    test('conversation visible après acceptation', () async {
      final invites = LocalMessageInvitationRepository.instance;
      final conv = LocalConversationRepository.instance;
      final pending = invites.pendingFor('me').where(
            (i) => i.type == MessageInvitationType.message,
          );
      if (pending.isEmpty) return;
      final msg = pending.first;
      final before = conv.acceptedConversations().length;
      await invites.accept(msg.id);
      await conv.acceptInvitationAsConversation(msg);
      expect(conv.acceptedConversations().length, greaterThanOrEqualTo(before));
      expect(
        conv.acceptedConversations().any((c) => c.peerId == msg.senderId),
        isTrue,
      );
    });

    test('numéro jamais exposé dans le mode / invitations', () {
      final s = MessagingSettings(userId: 'phone-check');
      final encoded = '${s.mode}${s.accountPrivacy}${s.allowInvitationsFrom}';
      expect(encoded.toLowerCase().contains('phone'), isFalse);
      expect(encoded.contains('+'), isFalse);
      for (final i
          in LocalMessageInvitationRepository.instance.pendingFor('me')) {
        expect(i.preview.contains(RegExp(r'\+?\d{6,}')), isFalse);
        expect(i.senderName.contains(RegExp(r'\+?\d{6,}')), isFalse);
      }
    });
  });

  group('Jarvis — accueil & session', () {
    test('conversation vide affiche la salutation (flag)', () {
      final session = JarvisConversationSession();
      expect(session.showWelcomeHome, isTrue);
    });

    test('prénom extrait correctement', () {
      expect(firstNameFromDisplayName('Neville Kukaba'), 'Neville');
      expect(firstNameFromDisplayName(''), '');
      expect(firstNameFromDisplayName('   '), '');
    });

    test('premier message fait disparaître l’accueil', () {
      final session = JarvisConversationSession();
      expect(session.showWelcomeHome, isTrue);
      session.addMessage(
        JarvisChatMessage(
          id: 'u1',
          role: JarvisMessageRole.user,
          text: 'Salut',
        ),
      );
      expect(session.showWelcomeHome, isFalse);
    });

    test('accueil ne réapparaît pas après réponse Jarvis', () {
      final session = JarvisConversationSession();
      session.addMessage(
        JarvisChatMessage(
          id: 'u1',
          role: JarvisMessageRole.user,
          text: 'Salut',
        ),
      );
      session.addMessage(
        JarvisChatMessage(
          id: 'j1',
          role: JarvisMessageRole.jarvis,
          text: 'Bonjour',
        ),
      );
      expect(session.showWelcomeHome, isFalse);
    });

    test('nouvelle conversation vide affiche à nouveau l’accueil', () {
      final session = JarvisConversationSession();
      session.addMessage(
        JarvisChatMessage(
          id: 'u1',
          role: JarvisMessageRole.user,
          text: 'Salut',
        ),
      );
      session.newConversation();
      expect(session.showWelcomeHome, isTrue);
    });

    test('commande vocale (fromVoice) fait disparaître l’accueil', () {
      final session = JarvisConversationSession();
      session.addMessage(
        JarvisChatMessage(
          id: 'u-v',
          role: JarvisMessageRole.user,
          text: 'Ouvre le chat',
          fromVoice: true,
          messageType: JarvisMessageType.voiceTranscript,
        ),
      );
      expect(session.showWelcomeHome, isFalse);
    });

    test('suggestion rapide (message utilisateur) fait disparaître l’accueil',
        () {
      final session = JarvisConversationSession();
      session.addMessage(
        JarvisChatMessage(
          id: 'u-s',
          role: JarvisMessageRole.user,
          text: 'Recherche un utilisateur',
        ),
      );
      expect(session.showWelcomeHome, isFalse);
    });
  });

  group('Jarvis — UI accueil', () {
    testWidgets(
        'conversation vide affiche Bonjour + présentation + suggestions',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      JarvisConversationSession.shared.resetForTests();
      await tester.pumpWidget(
        const MaterialApp(home: JarvisChatPage(embedded: true)),
      );
      await tester.pump();

      final first = firstNameFromDisplayName(MockData.currentUser.displayName);
      final greeting = first.isEmpty ? 'Bonjour' : 'Bonjour $first';
      expect(find.text(greeting), findsOneWidget);
      expect(
        find.textContaining('Je suis Jarvis, votre assistant intelligent'),
        findsOneWidget,
      );
      expect(find.text('Que peux-tu faire dans FUNET ?'), findsOneWidget);
      expect(
        find.textContaining('confirmation avant toute action sensible'),
        findsOneWidget,
      );

      final statusVisible = find.text('Disponible').evaluate().isNotEmpty ||
          find.text('Hors ligne').evaluate().isNotEmpty ||
          find.text('Connexion en cours').evaluate().isNotEmpty ||
          find.text('Indisponible').evaluate().isNotEmpty;
      expect(statusVisible, isTrue);
    });

    testWidgets('suggestions rapides visibles et accessibles', (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      JarvisConversationSession.shared.resetForTests();
      await tester.pumpWidget(
        const MaterialApp(home: JarvisChatPage(embedded: true)),
      );
      await tester.pump();

      for (final label in [
        'Que peux-tu faire dans FUNET ?',
        'Ouvre mes nouveaux messages',
        'Aide-moi à créer une publication',
        'Recherche un utilisateur',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.byType(ActionChip), findsNWidgets(4));
    });

    testWidgets('espaces seuls ne déclenchent pas Envoyer', (tester) async {
      final controller = TextEditingController();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FunetSmartInput(
              mode: FunetSmartInputMode.jarvis,
              controller: controller,
              enableVoice: true,
              onSubmit: (_) {},
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pumpAndSettle();
      expect(find.byType(FunetVoicePulseButton), findsOneWidget);
      expect(find.byTooltip('Envoyer'), findsNothing);
    });
  });
}
