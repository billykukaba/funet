import 'package:flutter/material.dart';
import 'package:funet/core/data/story_mock_data.dart';
import 'package:funet/core/navigation/funet_fullscreen_route.dart';
import 'package:funet/features/story/presentation/funet_status_fullscreen_page.dart';

/// Lecteur plein écran des Statuts Chat — délègue à [FunetStatusFullscreenPage].
///
/// API inchangée pour Chat / strip / bridge.
class StoryViewerPage extends StatelessWidget {
  const StoryViewerPage({
    super.key,
    required this.stories,
    this.initialIndex = 0,
    this.onStoryViewed,
  });

  final List<StoryItem> stories;
  final int initialIndex;
  final ValueChanged<StoryItem>? onStoryViewed;

  static void open(
    BuildContext context, {
    required List<StoryItem> stories,
    int initialIndex = 0,
    ValueChanged<StoryItem>? onStoryViewed,
  }) {
    if (stories.isEmpty) return;
    final safeIndex = initialIndex.clamp(0, stories.length - 1);
    openFunetFullscreen(
      context,
      StoryViewerPage(
        stories: List<StoryItem>.unmodifiable(stories),
        initialIndex: safeIndex,
        onStoryViewed: onStoryViewed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FunetStatusFullscreenPage(
      stories: stories,
      initialIndex: initialIndex,
      onStoryViewed: onStoryViewed,
    );
  }
}
