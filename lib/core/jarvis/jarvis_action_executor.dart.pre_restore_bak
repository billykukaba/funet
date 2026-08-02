import 'package:flutter/material.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/voice/voice_pipeline_log.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/features/flow/presentation/live_view_page.dart';

abstract final class JarvisActionExecutor {
  static Future<void> execute(
    BuildContext context,
    JarvisCommandResponse response,
  ) async {
    if (!response.success) return;

    VoicePipelineLog.funetActionExecuted(response.action);

    switch (response.action) {
      case JarvisActions.openHome:
        FunetRootScope.maybeOf(context)?.selectTab(0);
        FunetRootNavigation.goHome();
      case JarvisActions.openChat:
        FunetRootScope.maybeOf(context)?.selectTab(2);
        FunetRootNavigation.goChat();
      case JarvisActions.openFlow:
        FunetRootScope.maybeOf(context)?.selectTab(1);
        FunetRootNavigation.goFlow();
      case JarvisActions.createPost:
        final text = response.payload['text'] as String? ?? '';
        _publishSimpleMessage(context, text);
      case JarvisActions.searchUser:
        final query = response.payload['query'] as String? ?? '';
        FunetInteractions.openSearch(
          context,
          scope: FunetSearchScope.profile,
          hint: 'Rechercher un créateur…',
          initialQuery: query,
        );
      case JarvisActions.openContent:
        final contentId = response.payload['contentId'] as String? ?? '';
        _openContent(context, contentId);
      case JarvisActions.openLive:
        final liveId = response.payload['liveId'] as String? ?? '';
        _openLive(context, liveId);
    }
  }

  static void _publishSimpleMessage(BuildContext context, String text) {
    if (text.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Message publié sur FUNET : $text'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static void _openContent(BuildContext context, String contentId) {
    String caption = 'ce contenu';
    for (final publication in MockData.publications) {
      if (publication.id == contentId) {
        caption = publication.caption.split('\n').first;
        break;
      }
    }
    FunetRootScope.maybeOf(context)?.selectTab(0);
    FunetRootNavigation.goHome();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Ouverture du contenu : $caption'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static void _openLive(BuildContext context, String liveId) {
    for (final stream in LiveMockData.liveStreams) {
      if (stream.id == liveId) {
        LiveViewPage.open(context, stream);
        return;
      }
    }
    FunetRootScope.maybeOf(context)?.selectTab(1);
    FunetRootNavigation.goFlow();
  }
}
