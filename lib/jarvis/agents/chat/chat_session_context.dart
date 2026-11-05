/// Chat session snapshot for JARVIS Core `chat_action` (no Flutter UI).
///
/// Mirrors Core [ChatSessionSnapshot]. Session context only — not Memory.
class ChatSessionContext {
  const ChatSessionContext({
    this.conversationId,
    this.title,
    this.localUser,
    this.localRole = 'member',
    this.isGroup = false,
    this.participants = const [],
    this.participantIds = const [],
    this.selectedMessageId,
    this.selectedMediaRef,
    this.selectedStatusId,
    this.currentSearch,
    this.recentMessages = const [],
    this.knownContacts = const [],
    this.pendingInvitations = const [],
    this.jarvisEnabled = true,
    this.metadata = const {},
  });

  final String? conversationId;
  final String? title;
  final String? localUser;
  final String localRole;
  final bool isGroup;
  final List<String> participants;
  final List<String> participantIds;
  final String? selectedMessageId;
  final String? selectedMediaRef;
  final String? selectedStatusId;
  final String? currentSearch;
  final List<String> recentMessages;
  final List<String> knownContacts;
  final List<String> pendingInvitations;
  final bool jarvisEnabled;
  final Map<String, dynamic> metadata;

  Map<String, dynamic> toCorePayload() => {
        if (conversationId != null) 'conversation_id': conversationId,
        if (title != null) 'title': title,
        if (localUser != null) 'local_user': localUser,
        'local_role': localRole,
        'is_group': isGroup,
        'participants': participants,
        'participant_ids': participantIds,
        if (selectedMessageId != null) 'selected_message_id': selectedMessageId,
        if (selectedMediaRef != null) 'selected_media_ref': selectedMediaRef,
        if (selectedStatusId != null) 'selected_status_id': selectedStatusId,
        if (currentSearch != null) 'current_search': currentSearch,
        'recent_messages': recentMessages,
        'known_contacts': knownContacts,
        'pending_invitations': pendingInvitations,
        'jarvis_enabled': jarvisEnabled,
        'metadata': metadata,
      };
}
