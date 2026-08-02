import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/commerce/commerce_models.dart';
import 'package:funet/core/commerce/premium_subscription.dart';
import 'package:funet/core/integrity/integrity_repository.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/message_action_service.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/social/relationship_models.dart';

void main() {
  group('Relations sociales', () {
    test('abonnement simple ≠ amitié', () async {
      final repo = LocalRelationshipRepository.instance;
      final a = await repo.follow('userA', 'userB');
      expect(a.isFollowing, isTrue);
      expect(a.isFriend, isFalse);
      expect(a.state, RelationshipState.following);
    });

    test('abonnement réciproque → amitié', () async {
      final repo = LocalRelationshipRepository.instance;
      await repo.follow('alice', 'bob');
      await repo.follow('bob', 'alice');
      final a = repo.get('alice', 'bob');
      expect(a.isFriend, isTrue);
      expect(a.state, RelationshipState.friend);
    });

    test('blocage coupe la relation', () async {
      final repo = LocalRelationshipRepository.instance;
      await repo.follow('x', 'y');
      await repo.block('x', 'y');
      expect(repo.get('x', 'y').state, RelationshipState.blocked);
      expect(repo.get('x', 'y').isFriend, isFalse);
    });
  });

  group('Modes de messagerie', () {
    test('un seul mode actif — exclusivité', () {
      final settings = MessagingSettings(userId: 'me');
      expect(settings.mode, MessagingPrivacyMode.public);
      settings.setMode(MessagingPrivacyMode.secure);
      expect(settings.mode, MessagingPrivacyMode.secure);
      settings.setMode(MessagingPrivacyMode.public);
      expect(settings.mode, MessagingPrivacyMode.public);
      // Pas d’état « les deux » possible : un seul champ enum.
    });

    test('compte privé ≠ messagerie sécurisée', () {
      final s = MessagingSettings(userId: 'me')
        ..accountPrivacy = AccountPrivacyMode.private
        ..mode = MessagingPrivacyMode.public;
      expect(s.accountPrivacy, AccountPrivacyMode.private);
      expect(s.mode, MessagingPrivacyMode.public);
    });
  });

  group('Invitations', () {
    test('pending n’est pas conversation Chat', () async {
      final invites = LocalMessageInvitationRepository.instance;
      final conv = LocalConversationRepository.instance;
      final before = conv.acceptedConversations().length;
      final pending = invites.pendingFor('me');
      expect(pending, isNotEmpty);
      // Aucune invitation pending dans acceptedConversations
      expect(
        conv.acceptedConversations().any(
              (c) => pending.any((p) => p.senderId == c.peerId),
            ),
        isFalse,
      );

      final msg = pending.firstWhere(
        (i) => i.type == MessageInvitationType.message,
      );
      await invites.accept(msg.id);
      await conv.acceptInvitationAsConversation(msg);
      expect(conv.acceptedConversations().length, greaterThan(before));
    });

    test('refus ne crée pas de conversation', () async {
      final invites = LocalMessageInvitationRepository.instance;
      final conv = LocalConversationRepository.instance;
      final count = conv.acceptedConversations().length;
      final pending = invites
          .pendingFor('me')
          .where((i) => i.type == MessageInvitationType.message)
          .toList();
      if (pending.isEmpty) return;
      await invites.decline(pending.first.id);
      expect(conv.acceptedConversations().length, count);
    });
  });

  group('Messages visuels', () {
    test('regroupement par auteur et fenêtre', () {
      final now = DateTime.now();
      final msgs = [
        FunetChatMessage(
          id: '1',
          text: 'a',
          isMine: true,
          sentAt: now,
        ),
        FunetChatMessage(
          id: '2',
          text: 'b',
          isMine: true,
          sentAt: now.add(const Duration(seconds: 10)),
        ),
        FunetChatMessage(
          id: '3',
          text: 'c',
          isMine: false,
          sentAt: now.add(const Duration(seconds: 20)),
        ),
      ];
      final groups = groupMessagesVisually(msgs);
      expect(groups.length, 2);
      expect(groups.first.messages.length, 2);
    });
  });

  group('Paiements sandbox', () {
    test('jamais succeeded côté client', () async {
      final repo = LocalSandboxPaymentRepository.instance;
      expect(repo.isLiveProviderConnected, isFalse);
      final tx = await repo.startCheckout(
        userId: 'me',
        provider: PaymentProvider.sandbox,
        productType: ProductType.premiumSubscription,
        amount: PremiumCatalog.price,
        autoRenew: true,
        label: 'Premium',
      );
      expect(tx.status, PaymentStatus.pending);
      expect(tx.status, isNot(PaymentStatus.succeeded));
      expect(tx.autoRenew, isTrue);
      expect(PremiumCatalog.price.cents, 1000);
      expect(PremiumCatalog.price.currency, 'USD');
    });

    test('annulation sandbox', () async {
      final repo = LocalSandboxPaymentRepository.instance;
      final tx = await repo.startCheckout(
        userId: 'me',
        provider: PaymentProvider.mPesa,
        productType: ProductType.premiumSubscription,
        amount: PremiumCatalog.price,
        autoRenew: false,
      );
      await repo.cancel(tx.id);
      expect(tx.status, PaymentStatus.cancelled);
    });
  });

  group('Promotions', () {
    test('création sans fausses vues (legacy sandbox)', () async {
      final repo = LocalPromotionRepository.instance;
      final c = await repo.create(
        PromotionCampaign(
          id: 'p1-${DateTime.now().microsecondsSinceEpoch}',
          userId: 'me',
          contentId: 'c1',
          contentTitle: 'Demo',
          budget: const MoneyAmount(cents: 2000, currency: 'USD'),
          objective: PromotionObjective.awareness,
          audience: 'all',
          region: 'Monde',
          duration: const Duration(days: 2),
        ),
      );
      expect(c.status, PromotionStatus.pending);
      expect(c.views, 0);
      expect(c.impressions, 0);
    });

    test('checkout non-Premium rejeté', () async {
      final repo = LocalSandboxPaymentRepository.instance;
      final tx = await repo.startCheckout(
        userId: 'me',
        provider: PaymentProvider.sandbox,
        productType: ProductType.contentPromotion,
        amount: const MoneyAmount(cents: 500, currency: 'USD'),
        autoRenew: false,
        label: 'Pack vues',
      );
      expect(tx.status, PaymentStatus.failed);
      expect(tx.providerReference, 'rejected-only-premium');
    });
  });

  group('Premium autorité', () {
    test('override client refusé — reste free/pending', () {
      final auth = PremiumSubscriptionAuthority.instance;
      final before = auth.get('u-override');
      expect(before.isActive, isFalse);
      final after = auth.rejectClientOverride('u-override');
      expect(after.isActive, isFalse);
    });
  });

  group('MessageActionService', () {
    test('sendTextMessage refuse vide', () async {
      final r = await MessageActionService.instance.sendTextMessage(
        conversationId: 'c1',
        text: '   ',
      );
      expect(r.ok, isFalse);
    });

    test('editMessage refuse non-owner', () async {
      final m = FunetChatMessage(
        id: '1',
        text: 'hi',
        isMine: false,
        sentAt: DateTime.now(),
      );
      final r = await MessageActionService.instance.editMessage(
        message: m,
        newText: 'hack',
        isOwner: false,
      );
      expect(r.kind, MessageActionResultKind.permissionDenied);
      expect(m.text, 'hi');
    });
  });

  group('Intégrité', () {
    test('double like refusé', () async {
      final repo = LocalIntegrityRepository.instance;
      final a = await repo.intendLike(
        userId: 'u',
        contentId: 'p',
        like: true,
      );
      expect(a.accepted, isTrue);
      final b = await repo.intendLike(
        userId: 'u',
        contentId: 'p',
        like: true,
      );
      expect(b.accepted, isFalse);
    });

    test('vue trop courte refusée', () async {
      final r = await LocalIntegrityRepository.instance.intendView(
        userId: 'u',
        contentId: 'p2',
        visibleFor: const Duration(milliseconds: 100),
      );
      expect(r.accepted, isFalse);
    });

    test('upload dangereux refusé', () async {
      final r = await LocalIntegrityRepository.instance.validateUpload(
        mimeType: 'application/octet-stream',
        sizeBytes: 100,
        fileName: 'virus.exe',
      );
      expect(r.accepted, isFalse);
    });

    test('spam invitations limité', () async {
      final repo = LocalIntegrityRepository.instance;
      var blocked = false;
      for (var i = 0; i < 8; i++) {
        final r = await repo.intendInvitation(
          senderId: 'spammer',
          receiverId: 'me',
        );
        if (!r.accepted) blocked = true;
      }
      expect(blocked, isTrue);
    });
  });
}
