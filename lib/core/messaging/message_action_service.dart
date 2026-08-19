/// Actions messagerie classiques — appelables par JARVIS (pas de simulation UI).
library;

import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/messaging_models.dart';

enum MessageActionResultKind {
  success,
  failure,
  permissionDenied,
  notFound,
  needsConfirmation,
  mediaTooLarge,
  offlineQueued,
}

class MessageActionResult {
  const MessageActionResult({
    required this.kind,
    this.message = '',
    this.payload = const {},
  });

  final MessageActionResultKind kind;
  final String message;
  final Map<String, dynamic> payload;

  bool get ok => kind == MessageActionResultKind.success;
}

/// Brouillons par conversation (messagerie classique uniquement).
class ChatDraftService {
  ChatDraftService._();
  static final ChatDraftService instance = ChatDraftService._();

  final Map<String, String> _drafts = {};

  void save(String conversationId, String text) {
    final t = text.trimRight();
    if (t.isEmpty) {
      _drafts.remove(conversationId);
    } else {
      _drafts[conversationId] = t;
    }
  }

  String? get(String conversationId) => _drafts[conversationId];

  void clear(String conversationId) => _drafts.remove(conversationId);
}

/// Service d’actions stables pour messagerie utilisateur ↔ utilisateur.
class MessageActionService {
  MessageActionService._();
  static final MessageActionService instance = MessageActionService._();

  Future<MessageActionResult> sendTextMessage({
    required String conversationId,
    required String text,
    String? replyToId,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return const MessageActionResult(
        kind: MessageActionResultKind.failure,
        message: 'Message vide',
      );
    }
    return MessageActionResult(
      kind: MessageActionResultKind.success,
      message: 'Message préparé',
      payload: {
        'conversationId': conversationId,
        'text': trimmed,
        if (replyToId != null) 'replyToId': replyToId,
      },
    );
  }

  Future<MessageActionResult> replyToMessage({
    required String conversationId,
    required String messageId,
    required String text,
  }) =>
      sendTextMessage(
        conversationId: conversationId,
        text: text,
        replyToId: messageId,
      );

  Future<MessageActionResult> reactToMessage({
    required String messageId,
    required String emoji,
    required bool active,
  }) async {
    return MessageActionResult(
      kind: MessageActionResultKind.success,
      payload: {
        'messageId': messageId,
        'emoji': emoji,
        'active': active,
      },
    );
  }

  Future<MessageActionResult> editMessage({
    required FunetChatMessage message,
    required String newText,
    required bool isOwner,
  }) async {
    if (!isOwner) {
      return const MessageActionResult(
        kind: MessageActionResultKind.permissionDenied,
        message: 'Impossible de modifier le message d’un autre utilisateur',
      );
    }
    final t = newText.trim();
    if (t.isEmpty) {
      return const MessageActionResult(
        kind: MessageActionResultKind.failure,
        message: 'Texte vide',
      );
    }
    message.text = t;
    message.isEdited = true;
    return const MessageActionResult(kind: MessageActionResultKind.success);
  }

  Future<MessageActionResult> deleteMessage({
    required FunetChatMessage message,
    required bool isOwner,
    required bool forEveryone,
  }) async {
    if (forEveryone && !isOwner) {
      return const MessageActionResult(
        kind: MessageActionResultKind.permissionDenied,
        message: 'Suppression pour tout le monde non autorisée',
      );
    }
    if (forEveryone) {
      return const MessageActionResult(
        kind: MessageActionResultKind.needsConfirmation,
        message: 'Confirmer la suppression pour tout le monde',
      );
    }
    message.isDeleted = true;
    return const MessageActionResult(kind: MessageActionResultKind.success);
  }

  Future<MessageActionResult> searchMessages({
    required List<FunetChatMessage> messages,
    required String query,
  }) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return const MessageActionResult(
        kind: MessageActionResultKind.failure,
        message: 'Requête vide',
      );
    }
    final hits = messages
        .where((m) => !m.isDeleted && m.text.toLowerCase().contains(q))
        .map((m) => m.id)
        .toList();
    return MessageActionResult(
      kind: MessageActionResultKind.success,
      payload: {'ids': hits, 'count': hits.length},
    );
  }

  Future<MessageActionResult> markMessageAsRead({
    required FunetChatMessage message,
  }) async {
    if (message.isMine) {
      return const MessageActionResult(
        kind: MessageActionResultKind.failure,
        message: 'Message déjà côté expéditeur',
      );
    }
    message.status = FunetMessageStatus.read;
    return const MessageActionResult(kind: MessageActionResultKind.success);
  }

  Future<MessageActionResult> openConversation({
    required String conversationId,
  }) async {
    if (conversationId.isEmpty) {
      return const MessageActionResult(
        kind: MessageActionResultKind.notFound,
        message: 'Conversation introuvable',
      );
    }
    return MessageActionResult(
      kind: MessageActionResultKind.success,
      payload: {'conversationId': conversationId},
    );
  }

  Future<MessageActionResult> sendVoiceMessage({
    required String conversationId,
    required Duration duration,
  }) async {
    if (duration.inMilliseconds < 400) {
      return const MessageActionResult(
        kind: MessageActionResultKind.failure,
        message: 'Enregistrement trop court',
      );
    }
    return MessageActionResult(
      kind: MessageActionResultKind.success,
      payload: {
        'conversationId': conversationId,
        'durationMs': duration.inMilliseconds,
      },
    );
  }

  Future<MessageActionResult> sendMedia({
    required String conversationId,
    required int sizeBytes,
    required String mimeType,
  }) async {
    const maxBytes = 50 * 1024 * 1024;
    if (sizeBytes <= 0 || sizeBytes > maxBytes) {
      return const MessageActionResult(
        kind: MessageActionResultKind.mediaTooLarge,
        message: 'Média trop volumineux',
      );
    }
    return MessageActionResult(
      kind: MessageActionResultKind.success,
      payload: {
        'conversationId': conversationId,
        'mimeType': mimeType,
        'sizeBytes': sizeBytes,
      },
    );
  }

  Future<MessageActionResult> readLatestMessage({
    required List<FunetChatMessage> messages,
  }) async {
    FunetChatMessage? last;
    for (final m in messages.reversed) {
      if (!m.isMine && !m.isDeleted) {
        last = m;
        break;
      }
    }
    if (last == null) {
      return const MessageActionResult(
        kind: MessageActionResultKind.notFound,
        message: 'Aucun message à lire',
      );
    }
    return markMessageAsRead(message: last);
  }

  Future<MessageActionResult> startVoiceRecording({
    required String conversationId,
  }) async =>
      MessageActionResult(
        kind: MessageActionResultKind.success,
        payload: {'conversationId': conversationId, 'phase': 'recording'},
      );

  Future<MessageActionResult> stopVoiceRecording({
    required String conversationId,
  }) async =>
      MessageActionResult(
        kind: MessageActionResultKind.success,
        payload: {'conversationId': conversationId, 'phase': 'preview'},
      );

  Future<MessageActionResult> cancelVoiceRecording({
    required String conversationId,
  }) async =>
      MessageActionResult(
        kind: MessageActionResultKind.success,
        payload: {'conversationId': conversationId, 'phase': 'idle'},
      );

  Future<MessageActionResult> openGallery({
    required String conversationId,
  }) async =>
      MessageActionResult(
        kind: MessageActionResultKind.success,
        payload: {'conversationId': conversationId, 'panel': 'gallery'},
      );

  /// Menu unique Caméra (photo / vidéo / galerie).
  Future<MessageActionResult> openMediaMenu({
    required String conversationId,
  }) async =>
      MessageActionResult(
        kind: MessageActionResultKind.success,
        payload: {'conversationId': conversationId, 'panel': 'media'},
      );

  Future<MessageActionResult> openEmojiPanel({
    required String conversationId,
  }) async =>
      MessageActionResult(
        kind: MessageActionResultKind.success,
        payload: {'conversationId': conversationId, 'panel': 'emoji'},
      );
}
