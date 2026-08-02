/// Accès messagerie — une seule source de vérité pour le bouton Message.
library;

import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/integrity/integrity_repository.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/social/relationship_models.dart';

MessagingPrivacyMode messagingModeFromLegacy(MessagingPrivacy privacy) {
  return privacy == MessagingPrivacy.secure
      ? MessagingPrivacyMode.secure
      : MessagingPrivacyMode.public;
}

/// Mode effectif du propriétaire de profil (settings locaux pour « moi »).
MessagingPrivacyMode effectiveMessagingMode(UserProfile owner) {
  if (owner.id == MockData.currentUser.id) {
    return LocalMessagingSettingsRepository.instance.get(owner.id).mode;
  }
  return messagingModeFromLegacy(owner.messagingPrivacy);
}

bool isAuthorizedSecureContact({
  required String viewerId,
  required String ownerId,
}) {
  final rel = LocalRelationshipRepository.instance.get(viewerId, ownerId);
  if (rel.isBlocked || rel.isRestricted) return false;
  // Contacts autorisés mock : amitié ou abonnement réciproque.
  return rel.isFriend || rel.isMutualFollowing;
}

/// Règle unique d’affichage du bouton Message (tous écrans).
bool canShowMessageButton({
  required String viewerId,
  required String profileOwnerId,
  required MessagingPrivacyMode messagingMode,
  required RelationshipState relationship,
  required bool isAuthorizedSecureContact,
}) {
  if (viewerId == profileOwnerId) return false;
  if (relationship == RelationshipState.blocked) return false;
  if (messagingMode == MessagingPrivacyMode.secure) {
    return isAuthorizedSecureContact;
  }
  return true;
}

bool canShowMessageButtonForProfiles({
  required UserProfile viewer,
  required UserProfile profileOwner,
}) {
  final mode = effectiveMessagingMode(profileOwner);
  final rel =
      LocalRelationshipRepository.instance.get(viewer.id, profileOwner.id);
  return canShowMessageButton(
    viewerId: viewer.id,
    profileOwnerId: profileOwner.id,
    messagingMode: mode,
    relationship: rel.state,
    isAuthorizedSecureContact: isAuthorizedSecureContact(
      viewerId: viewer.id,
      ownerId: profileOwner.id,
    ),
  );
}

enum MessageOpenResult {
  openedConversation,
  invitationCreated,
  invitationRejected,
  denied,
}

/// Ouvre une conversation existante, crée une invitation (public), ou refuse.
Future<MessageOpenResult> openMessageFlow({
  required UserProfile viewer,
  required UserProfile profileOwner,
}) async {
  if (!canShowMessageButtonForProfiles(
    viewer: viewer,
    profileOwner: profileOwner,
  )) {
    return MessageOpenResult.denied;
  }

  final existing = LocalConversationRepository.instance
      .acceptedConversations()
      .any((c) => c.peerId == profileOwner.id);
  if (existing) return MessageOpenResult.openedConversation;

  final mode = effectiveMessagingMode(profileOwner);
  if (mode == MessagingPrivacyMode.secure) {
    // Contact autorisé : conversation directe.
    return MessageOpenResult.openedConversation;
  }

  // Messagerie publique : invitation uniquement (pas Chat direct).
  final gate = await LocalIntegrityRepository.instance.intendInvitation(
    senderId: viewer.id,
    receiverId: profileOwner.id,
  );
  if (!gate.accepted) return MessageOpenResult.invitationRejected;

  await LocalMessageInvitationRepository.instance.create(
    MessageInvitation(
      id: 'inv-out-${DateTime.now().microsecondsSinceEpoch}',
      senderId: viewer.id,
      senderName: viewer.displayName,
      senderAvatar: viewer.profilePicture,
      receiverId: profileOwner.id,
      type: MessageInvitationType.message,
      preview: 'Souhaite démarrer une conversation',
    ),
  );
  return MessageOpenResult.invitationCreated;
}

String firstNameFromDisplayName(String displayName) {
  final trimmed = displayName.trim();
  if (trimmed.isEmpty) return '';
  return trimmed.split(RegExp(r'\s+')).first;
}
