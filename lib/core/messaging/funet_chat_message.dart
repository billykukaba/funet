import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/models/chat_message.dart';

/// Message enrichi pour l’UI Flow Bubble — compatible avec [ChatMessage].
class FunetChatMessage {
  FunetChatMessage({
    required this.id,
    required this.text,
    required this.isMine,
    required this.sentAt,
    this.type = FunetMessageType.text,
    this.status = FunetMessageStatus.sent,
    this.replyToId,
    this.replyPreview,
    this.replyAuthor,
    this.audioDuration = Duration.zero,
    this.transcript,
    this.reactions = const {},
    this.isEdited = false,
    this.isDeleted = false,
    this.fromVoice = false,
  });

  final String id;
  String text;
  final bool isMine;
  final DateTime sentAt;
  FunetMessageType type;
  FunetMessageStatus status;
  String? replyToId;
  String? replyPreview;
  String? replyAuthor;
  Duration audioDuration;
  String? transcript;
  Map<String, int> reactions;
  bool isEdited;
  bool isDeleted;
  bool fromVoice;

  factory FunetChatMessage.fromLegacy(ChatMessage m) {
    final voice = m.text.startsWith('🎤 ');
    return FunetChatMessage(
      id: m.id,
      text: voice ? m.text.substring(2).trim() : m.text,
      isMine: m.isMine,
      sentAt: m.sentAt,
      type: voice ? FunetMessageType.voice : FunetMessageType.text,
      fromVoice: voice,
      transcript: voice ? m.text.substring(2).trim() : null,
      audioDuration: voice
          ? Duration(
              seconds: m.text.split(RegExp(r'\s+')).length.clamp(3, 40),
            )
          : Duration.zero,
    );
  }

  ChatMessage toLegacy() {
    final prefix = type == FunetMessageType.voice ? '🎤 ' : '';
    return ChatMessage(
      id: id,
      text: '$prefix$text',
      isMine: isMine,
      sentAt: sentAt,
    );
  }
}

/// Regroupement visuel uniquement (pas de fusion de données).
enum MessageGroupPosition {
  /// Message isolé.
  single,

  /// Premier d’une série.
  first,

  /// Au milieu d’une série.
  middle,

  /// Dernier d’une série.
  last,
}

MessageGroupPosition resolveMessageGroupPosition({
  required int index,
  required int length,
}) {
  if (length <= 1) return MessageGroupPosition.single;
  if (index == 0) return MessageGroupPosition.first;
  if (index == length - 1) return MessageGroupPosition.last;
  return MessageGroupPosition.middle;
}

class MessageVisualGroup {
  const MessageVisualGroup({
    required this.messages,
    required this.showAvatar,
    required this.showTail,
    required this.showTime,
  });

  final List<FunetChatMessage> messages;
  final bool showAvatar;
  final bool showTail;
  final bool showTime;
}

List<MessageVisualGroup> groupMessagesVisually(
  List<FunetChatMessage> messages, {
  Duration window = const Duration(minutes: 2),
}) {
  if (messages.isEmpty) return const [];
  final groups = <MessageVisualGroup>[];
  var bucket = <FunetChatMessage>[messages.first];

  for (var i = 1; i < messages.length; i++) {
    final prev = bucket.last;
    final cur = messages[i];
    final sameAuthor = prev.isMine == cur.isMine;
    final close = cur.sentAt.difference(prev.sentAt).abs() <= window;
    final compatible = prev.type != FunetMessageType.system &&
        cur.type != FunetMessageType.system &&
        !prev.isDeleted &&
        !cur.isDeleted;

    if (sameAuthor && close && compatible) {
      bucket.add(cur);
    } else {
      groups.add(_finalizeGroup(bucket));
      bucket = [cur];
    }
  }
  groups.add(_finalizeGroup(bucket));
  return groups;
}

MessageVisualGroup _finalizeGroup(List<FunetChatMessage> bucket) {
  return MessageVisualGroup(
    messages: List.unmodifiable(bucket),
    showAvatar: true,
    showTail: true,
    showTime: true,
  );
}

/// Conversations acceptées uniquement pour la liste Chat.
class FunetConversation {
  FunetConversation({
    required this.id,
    required this.peerId,
    required this.peerName,
    required this.peerAvatar,
    required this.lastMessage,
    required this.updatedAt,
    this.status = ConversationStatus.accepted,
    this.unreadCount = 0,
    this.isPinned = false,
    this.isMuted = false,
    this.isGroup = false,
  });

  final String id;
  final String peerId;
  final String peerName;
  final String peerAvatar;
  String lastMessage;
  DateTime updatedAt;
  ConversationStatus status;
  int unreadCount;
  bool isPinned;
  bool isMuted;
  bool isGroup;
}

abstract class ConversationRepository {
  List<FunetConversation> acceptedConversations();
  Future<FunetConversation?> acceptInvitationAsConversation(
    MessageInvitation invitation,
  );
}

class LocalConversationRepository implements ConversationRepository {
  LocalConversationRepository._();
  static final LocalConversationRepository instance =
      LocalConversationRepository._();

  final List<FunetConversation> _extra = [];

  @override
  List<FunetConversation> acceptedConversations() {
    // Source mock ChatMockData mappée à l’extérieur + invitations acceptées.
    return List.unmodifiable(_extra);
  }

  @override
  Future<FunetConversation?> acceptInvitationAsConversation(
    MessageInvitation invitation,
  ) async {
    if (invitation.type != MessageInvitationType.message) return null;
    final c = FunetConversation(
      id: 'conv-${invitation.id}',
      peerId: invitation.senderId,
      peerName: invitation.senderName,
      peerAvatar: invitation.senderAvatar,
      lastMessage: invitation.preview,
      updatedAt: DateTime.now(),
      status: ConversationStatus.accepted,
      unreadCount: 1,
    );
    _extra.insert(0, c);
    return c;
  }
}
