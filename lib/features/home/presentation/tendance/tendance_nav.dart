import 'package:flutter/material.dart';
import 'package:funet/core/data/tendance_mock_data.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/features/home/presentation/tendance/tendance_detail_page.dart';
import 'package:funet/features/home/presentation/tendance/tendance_history_page.dart';
import 'package:funet/features/home/presentation/tendance/tendance_immersive_page.dart';
import 'package:funet/features/home/presentation/tendance/tendance_why_page.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_ai_preview_sheet.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_omni_summary_sheet.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_more_menu.dart';
import 'package:funet/features/home/presentation/tendance/widgets/tendance_share_sheet.dart';

/// Helpers navigation Tendance (UI mock).
abstract final class TendanceNav {
  static void openDetail(BuildContext context, TendanceTopic topic) {
    TendanceSessionStore.recordView(topic);
    openFunetFullscreen(context, TendanceDetailPage(topic: topic));
  }

  static void openImmersive(BuildContext context, TendanceTopic topic) {
    final videos = TendanceMockData.immersiveFor(topic.id);
    if (videos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aucune vidéo immersive pour cette tendance'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    openFunetFullscreen(
      context,
      TendanceImmersivePage(topic: topic, videos: videos),
    );
  }

  static void openHistory(BuildContext context) {
    openFunetFullscreen(context, const TendanceHistoryPage());
  }

  static void openWhy(BuildContext context, TendanceTopic topic) {
    openFunetFullscreen(context, TendanceWhyPage(topic: topic));
  }

  static Future<void> showMore(
    BuildContext context,
    TendanceTopic topic, {
    VoidCallback? onChanged,
  }) {
    return showTendanceMoreMenu(
      context,
      topic: topic,
      onChanged: onChanged ?? () {},
    );
  }

  static Future<void> showShare(BuildContext context, TendanceTopic topic) {
    return showTendanceShareSheet(context, topic);
  }

  static Future<void> showOmniSummary(
    BuildContext context,
    TendanceTopic topic,
  ) {
    return showTendanceOmniSummary(context, topic);
  }

  static Future<void> showAiPreview(
    BuildContext context,
    TendancePublication publication, {
    TendanceTopic? topic,
  }) {
    return showTendanceAiPreview(
      context,
      publication,
      topic: topic ?? TendanceMockData.topicById(publication.topicId),
    );
  }
}
