/// FUNET live Chat UI bridge — Phase 2.
library;

import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/story/status_state_repository.dart';
import 'package:funet/features/fusion/presentation/fusion_call_page.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/home/presentation/invitations/funet_invitations_page.dart';
import 'package:funet/features/story/presentation/story_viewer_page.dart';
import 'package:funet/omni/agents/chat/chat_engine.dart';

/// Wires navigation-only Chat UI actions. Intelligence stays in Core.
class FunetLiveChatBridge implements ChatFunetBridge {
  FunetLiveChatBridge(this.context);

  final BuildContext context;

  @override
  void openChatTab() {
    FunetRootNavigation.goChat();
  }

  @override
  void openConversation({String? contactName, String? conversationId}) {
    FunetRootNavigation.goChat();
  }

  @override
  void openInvitations() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const FunetInvitationsPage(),
      ),
    );
  }

  @override
  void openStatusViewer({String? statusId}) {
    final stories = StatusStateRepository.instance.stories;
    if (stories.isEmpty) return;
    var index = 0;
    if (statusId != null) {
      final i = stories.indexWhere((s) => s.id == statusId);
      if (i >= 0) index = i;
    }
    StoryViewerPage.open(
      context,
      stories: stories,
      initialIndex: index,
      onStoryViewed: (story) {
        StatusStateRepository.instance.markViewed(story.id);
      },
    );
  }
}

/// Attach / detach live Chat bridges from ChatPage.
abstract final class ChatBridgeWiring {
  static void attach(BuildContext context) {
    ChatBridgeHost.live = FunetLiveChatBridge(context);
    ChatSessionOpsHost.live = FunetLiveChatSessionOps(
      onCall: ({required bool video, String? contactName}) async {
        FusionCallPage.open(
          context,
          mode: video ? FusionMode.video : FusionMode.vocal,
          participants: [
            if (contactName != null && contactName.isNotEmpty) contactName,
            'Vous',
          ],
          title: contactName,
        );
        return true;
      },
    );
  }

  static void detach() {
    if (ChatBridgeHost.live is FunetLiveChatBridge) {
      ChatBridgeHost.live = null;
    }
    if (ChatSessionOpsHost.live is FunetLiveChatSessionOps) {
      ChatSessionOpsHost.live = null;
    }
  }
}
