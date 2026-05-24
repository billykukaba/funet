import 'package:flutter/material.dart';
import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/widgets/glass_card.dart';
import 'package:funet/features/flow/presentation/widgets/flow_clip_view.dart';
import 'package:funet/features/flow/presentation/widgets/flow_sub_feature_bar.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/features/flow/presentation/widgets/live_sub_feature_feed.dart';
import 'package:funet/core/settings/data/flow_settings_data.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';

/// Main Flow section — short videos by default; LIVE is a sub-feature.
class FlowPage extends StatefulWidget {
  const FlowPage({super.key});

  @override
  State<FlowPage> createState() => _FlowPageState();
}

class _FlowPageState extends State<FlowPage> {
  bool _liveSubFeatureOpen = false;
  late final PageController _shortController;

  @override
  void initState() {
    super.initState();
    _shortController = PageController();
  }

  @override
  void dispose() {
    _shortController.dispose();
    super.dispose();
  }

  void _toggleLiveSubFeature() {
    setState(() => _liveSubFeatureOpen = !_liveSubFeatureOpen);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (_liveSubFeatureOpen) {
          setState(() => _liveSubFeatureOpen = false);
        } else {
          FunetBackNavigation.pop(context);
        }
      },
      child: Scaffold(
      backgroundColor: Colors.transparent,
      body: FunetBackgroundLayer(
        scope: FunetBackgroundScope.flow,
        child: SafeArea(
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
              child: Row(
                children: [
                  FunetBackButton(
                    onPressed: () {
                      if (_liveSubFeatureOpen) {
                        setState(() => _liveSubFeatureOpen = false);
                      } else {
                        FunetBackNavigation.pop(context);
                      }
                    },
                  ),
                  Expanded(
                    child: Text(
                      'Flow',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => openFlowSettings(context),
                    icon: const Icon(Icons.tune),
                    tooltip: 'Paramètres Flow',
                  ),
                  IconButton(
                    onPressed: () => FunetInteractions.openSearch(
                      context,
                      scope: _liveSubFeatureOpen
                          ? FunetSearchScope.live
                          : FunetSearchScope.flow,
                      hint: _liveSubFeatureOpen
                          ? 'Rechercher un live, créateur…'
                          : 'Rechercher Flow…',
                    ),
                    icon: const Icon(Icons.search),
                  ),
                ],
              ),
            ),
            FlowSubFeatureBar(
              liveActive: _liveSubFeatureOpen,
              onLiveTap: _toggleLiveSubFeature,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: _liveSubFeatureOpen
                      ? const LiveSubFeatureFeed(
                          key: ValueKey('live-feed'),
                        )
                      : _ShortVideoFeed(
                          key: const ValueKey('short-feed'),
                          controller: _shortController,
                        ),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: _FlowAI(),
            ),
          ],
        ),
        ),
      ),
      ),
    );
  }
}

/// Default Flow content — short videos.
class _ShortVideoFeed extends StatelessWidget {
  const _ShortVideoFeed({super.key, required this.controller});

  final PageController controller;

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: controller,
      scrollDirection: Axis.vertical,
      itemCount: FlowMockData.shortVideos.length,
      itemBuilder: (_, index) {
        return FlowShortClipView(clip: FlowMockData.shortVideos[index]);
      },
    );
  }
}

class _FlowAI extends StatelessWidget {
  const _FlowAI();

  @override
  Widget build(BuildContext context) {
    return const GlassCard(
      child: Row(
        children: [
          Icon(Icons.auto_awesome),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Create videos with AI: captions, effects, ideas, voice tools',
            ),
          ),
          Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
