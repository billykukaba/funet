/// Chat session ops contracts — Phase 2 wired to [MessageActionService].
///
/// No Flutter widgets here.
library;

import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/message_action_service.dart';
import 'package:funet/core/messaging/messaging_models.dart';

abstract class ChatSessionOps {
  Future<bool> sendMessage({
    required String conversationId,
    required String body,
    String? replyToMessageId,
  });

  Future<bool> editMessage({
    required FunetChatMessage message,
    required String newText,
    required bool isOwner,
  });

  Future<bool> deleteMessage({
    required FunetChatMessage message,
    required bool isOwner,
    bool forEveryone = false,
  });

  Future<bool> openConversation({String? contactName, String? conversationId});

  Future<List<Map<String, dynamic>>> searchMessages({
    required List<FunetChatMessage> messages,
    required String query,
  });

  Future<bool> sendMedia({
    required String conversationId,
    required int sizeBytes,
    required String mimeType,
  });

  Future<bool> acceptInvitation(String invitationId);

  Future<bool> declineInvitation(String invitationId);

  Future<bool> startCall({required bool video, String? contactName});
}

/// Host for the live FUNET ops adapter (wired from Chat UI).
abstract final class ChatSessionOpsHost {
  static ChatSessionOps? live;
}

class NoopChatSessionOps implements ChatSessionOps {
  @override
  Future<bool> sendMessage({
    required String conversationId,
    required String body,
    String? replyToMessageId,
  }) async =>
      false;

  @override
  Future<bool> editMessage({
    required FunetChatMessage message,
    required String newText,
    required bool isOwner,
  }) async =>
      false;

  @override
  Future<bool> deleteMessage({
    required FunetChatMessage message,
    required bool isOwner,
    bool forEveryone = false,
  }) async =>
      false;

  @override
  Future<bool> openConversation({
    String? contactName,
    String? conversationId,
  }) async =>
      false;

  @override
  Future<List<Map<String, dynamic>>> searchMessages({
    required List<FunetChatMessage> messages,
    required String query,
  }) async =>
      const [];

  @override
  Future<bool> sendMedia({
    required String conversationId,
    required int sizeBytes,
    required String mimeType,
  }) async =>
      false;

  @override
  Future<bool> acceptInvitation(String invitationId) async => false;

  @override
  Future<bool> declineInvitation(String invitationId) async => false;

  @override
  Future<bool> startCall({required bool video, String? contactName}) async =>
      false;
}

/// Live adapter over [MessageActionService] + invitation repository.
class FunetLiveChatSessionOps implements ChatSessionOps {
  FunetLiveChatSessionOps({
    MessageActionService? messages,
    MessageInvitationRepository? invitations,
    Future<bool> Function({required bool video, String? contactName})? onCall,
    Future<bool> Function({String? contactName, String? conversationId})?
        onOpenConversation,
  })  : _messages = messages ?? MessageActionService.instance,
        _invitations = invitations ?? LocalMessageInvitationRepository.instance,
        _onCall = onCall,
        _onOpen = onOpenConversation;

  final MessageActionService _messages;
  final MessageInvitationRepository _invitations;
  final Future<bool> Function({required bool video, String? contactName})?
      _onCall;
  final Future<bool> Function({String? contactName, String? conversationId})?
      _onOpen;

  @override
  Future<bool> sendMessage({
    required String conversationId,
    required String body,
    String? replyToMessageId,
  }) async {
    final r = await _messages.sendTextMessage(
      conversationId: conversationId,
      text: body,
      replyToId: replyToMessageId,
    );
    return r.ok;
  }

  @override
  Future<bool> editMessage({
    required FunetChatMessage message,
    required String newText,
    required bool isOwner,
  }) async {
    final r = await _messages.editMessage(
      message: message,
      newText: newText,
      isOwner: isOwner,
    );
    return r.ok;
  }

  @override
  Future<bool> deleteMessage({
    required FunetChatMessage message,
    required bool isOwner,
    bool forEveryone = false,
  }) async {
    final r = await _messages.deleteMessage(
      message: message,
      isOwner: isOwner,
      forEveryone: forEveryone,
    );
    return r.ok;
  }

  @override
  Future<bool> openConversation({
    String? contactName,
    String? conversationId,
  }) async {
    if (_onOpen != null) {
      return _onOpen(
        contactName: contactName,
        conversationId: conversationId,
      );
    }
    if (conversationId == null) return false;
    final r = await _messages.openConversation(conversationId: conversationId);
    return r.ok;
  }

  @override
  Future<List<Map<String, dynamic>>> searchMessages({
    required List<FunetChatMessage> messages,
    required String query,
  }) async {
    final r = await _messages.searchMessages(messages: messages, query: query);
    final hits = r.payload['results'];
    if (hits is List) {
      return hits
          .map((e) => e is Map<String, dynamic> ? e : <String, dynamic>{})
          .toList();
    }
    return const [];
  }

  @override
  Future<bool> sendMedia({
    required String conversationId,
    required int sizeBytes,
    required String mimeType,
  }) async {
    final r = await _messages.sendMedia(
      conversationId: conversationId,
      sizeBytes: sizeBytes,
      mimeType: mimeType,
    );
    return r.ok;
  }

  @override
  Future<bool> acceptInvitation(String invitationId) async {
    try {
      await _invitations.accept(invitationId);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> declineInvitation(String invitationId) async {
    try {
      await _invitations.decline(invitationId);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> startCall({required bool video, String? contactName}) async {
    if (_onCall != null) return _onCall(video: video, contactName: contactName);
    return true; // prepared — UI opens Fusion in Phase 2 host wiring
  }
}
