import 'package:flutter/material.dart';
import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/widgets/glass_card.dart';
import 'package:funet/features/flow/presentation/widgets/flow_clip_view.dart';
import 'package:funet/features/flow/presentation/widgets/flow_sub_feature_bar.dart';
import 'package:funet/core/interactions/funet_interactions.dart';
import 'package:funet/features/flow/presentation/widgets/live_sub_feature_feed.dart';
import 'package:funet/core/settings/data/flow_settings_data.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_bottom_bar_visibility.dart';
import 'package:funet/core/navigation/funet_scroll_nav_listener.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/widgets/funet_background_layer.dart';
import 'package:funet/core/theme/funet_icons.dart';

/// Main Flow section — Pour toi (accueil) · Live.
class FlowPage extends StatefulWidget {
  const FlowPage({super.key});

  /// CTA « Create videos with AI » — masqué tant que les outils ne sont pas prêts.
  /// Remettre à `true` pour réafficher Caption / Effect / Idea / Voice tools.
  static const bool showAiVideoTools = false;

  @override
  State<FlowPage> createState() => _FlowPageState();
}

class _FlowPageState extends State<FlowPage> {
  FlowSubFeature _active = FlowSubFeature.pourToi;
  late final PageController _shortController;

  @override
  void initState() {
    super.initState();
    _shortController = PageController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBottomBarIfThisTabIsActive();
  }

  @override
  void dispose() {
    final bar = FunetBottomBarVisibility.instance;
    if (bar.immersiveFeed) {
      bar.setImmersiveFeed(false);
      bar.setAutoHideActive(false);
      bar.show();
    }
    _shortController.dispose();
    super.dispose();
  }

  /// IndexedStack garde Flow vivant sous Home. La barre Home ne doit pas
  /// être pilotée tant que l’onglet affiché n’est pas Flow.
  void _syncBottomBarIfThisTabIsActive() {
    if (!FunetBottomBarVisibility.instance.flowTabActive) return;
    _syncBottomBarAutoHide();
  }

  void _syncBottomBarAutoHide() {
    final pourToi = _active == FlowSubFeature.pourToi;
    if (pourToi) {
      // Immersion totale : barre principale jamais visible pendant les vidéos.
      FunetBottomBarVisibility.instance.setImmersiveFeed(true);
      FunetBottomBarVisibility.instance.hide();
    } else {
      FunetBottomBarVisibility.instance.setImmersiveFeed(false);
      FunetBottomBarVisibility.instance.setAutoHideActive(false);
      FunetBottomBarVisibility.instance.show();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLive = _active == FlowSubFeature.live;
    if (FunetBottomBarVisibility.instance.flowTabActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _syncBottomBarIfThisTabIsActive();
      });
    }

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (isLive) {
          setState(() => _active = FlowSubFeature.pourToi);
          _syncBottomBarIfThisTabIsActive();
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
                          if (isLive) {
                            setState(() => _active = FlowSubFeature.pourToi);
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
                        icon: const FunetIcon(FunetSymbols.tune),
                        tooltip: 'Paramètres Flow',
                      ),
                      IconButton(
                        onPressed: () => FunetInteractions.openSearch(
                          context,
                          scope: isLive
                              ? FunetSearchScope.live
                              : FunetSearchScope.flow,
                          hint: isLive
                              ? 'Rechercher un live, créateur…'
                              : 'Rechercher Flow…',
                        ),
                        icon: const FunetIcon(FunetSymbols.search),
                      ),
                    ],
                  ),
                ),
                FlowSubFeatureBar(
                  active: _active,
                  onChanged: (feature) {
                    setState(() => _active = feature);
                    _syncBottomBarAutoHide();
                  },
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 320),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: isLive
                        ? const Padding(
                            key: ValueKey('live-feed'),
                            padding: EdgeInsets.fromLTRB(10, 0, 10, 10),
                            child: LiveSubFeatureFeed(),
                          )
                        : _ShortVideoFeed(
                            key: const ValueKey('short-feed'),
                            controller: _shortController,
                          ),
                  ),
                ),
                if (FlowPage.showAiVideoTools)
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

/// Pour toi — vidéos recommandées (immersion totale, barre absente).
class _ShortVideoFeed extends StatefulWidget {
  const _ShortVideoFeed({super.key, required this.controller});

  final PageController controller;

  @override
  State<_ShortVideoFeed> createState() => _ShortVideoFeedState();
}

class _ShortVideoFeedState extends State<_ShortVideoFeed> {
  @override
  Widget build(BuildContext context) {
    return FunetScrollNavListener(
      enabled: true,
      child: PageView.builder(
        controller: widget.controller,
        scrollDirection: Axis.vertical,
        itemCount: FlowMockData.shortVideos.length,
        onPageChanged: (_) {
          // Barre principale : toujours masquée pendant les vidéos Flow.
          FunetBottomBarVisibility.instance.hide();
        },
        itemBuilder: (_, index) {
          return FlowShortClipView(clip: FlowMockData.shortVideos[index]);
        },
      ),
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
          FunetIcon(FunetSymbols.autoAwesome),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Create videos with AI: captions, effects, ideas, voice tools',
            ),
          ),
          FunetIcon(FunetSymbols.chevronRight),
        ],
      ),
    );
  }
}
