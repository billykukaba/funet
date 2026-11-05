import 'package:flutter/material.dart';
import 'package:funet/features/chat/presentation/chat_page.dart';
import 'package:funet/features/discover/presentation/discover_page.dart';
import 'package:funet/features/flow/presentation/flow_page.dart';
import 'package:funet/features/home/presentation/home_page.dart';
import 'package:funet/features/me/presentation/me_page.dart';
import 'package:funet/features/fusion/presentation/fusion_page.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_bottom_bar_visibility.dart';
import 'package:funet/core/omni/context_engine.dart';
import 'package:funet/core/omni/omni_mic_button.dart';
import 'package:funet/core/voice/background_voice_service.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_tab_transition.dart';
import 'package:funet/features/root/presentation/widgets/glass_main_navigation_bar.dart';

/// Index des onglets principaux FUNET.
///
/// 0 Home · 1 Flow · 2 Découvrir · 3 Chat · 4 Fusion · 5 Moi
abstract final class FunetRootTabs {
  static const home = 0;
  static const flow = 1;
  static const discover = 2;
  static const chat = 3;
  static const fusion = 4;
  static const me = 5;
  static const count = 6;
}

class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int _currentIndex = FunetRootTabs.home;
  final _bottomBarVisibility = FunetBottomBarVisibility.instance;

  static const _pages = <Widget>[
    HomePage(),
    FlowPage(),
    DiscoverPage(),
    ChatPage(),
    FusionPage(),
    MePage(),
  ];

  @override
  void initState() {
    super.initState();
    _bottomBarVisibility.resetForTab(FunetRootTabs.home);
    _bottomBarVisibility.addListener(_onBottomBarVisibilityChanged);

    FunetRootNavigation.register(_selectTab);
    ContextEngine.instance.updateContext(
      currentScreen: 'home',
      currentTabIndex: FunetRootTabs.home,
    );
  }

  @override
  void dispose() {
    _bottomBarVisibility.removeListener(_onBottomBarVisibilityChanged);
    FunetRootNavigation.unregister();
    super.dispose();
  }

  void _onBottomBarVisibilityChanged() {
    if (mounted) setState(() {});
  }

  void _selectTab(int index) {
    if (index < 0 || index >= FunetRootTabs.count) return;
    if (index != _currentIndex) {
      _bottomBarVisibility.resetForTab(index);
    }
    setState(() => _currentIndex = index);
    ContextEngine.instance.updateContext(
      currentTabIndex: index,
      currentScreen: ContextEngine.screenForTab(index),
      clearOpenProfile: true,
      clearOpenConversation: true,
      clearWatchingLive: true,
      clearOpenPublication: true,
    );
    BackgroundVoiceService.instance.voiceState.setCurrentScreen(
      ContextEngine.screenForTab(index),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    // Ligne néon + rangée d’icônes + SafeArea.
    final navBarHeight =
        GlassMainNavigationBar.barContentHeight + bottomInset;
    final onHome = _currentIndex == FunetRootTabs.home;
    final barVisible = _bottomBarVisibility.isVisible;
    final omniBottom = barVisible ? 90.0 : 20.0;
    final motion = FunetMotion.duration(context, FunetMotion.medium);
    // Home : hauteur fixe. Le fil ne change pas de taille quand les icônes
    // glissent. Les autres onglets conservent leur masquage par hauteur.
    final barHeight = onHome
        ? navBarHeight
        : (barVisible ? navBarHeight : 0.0);

    return FunetRootScope(
      currentIndex: _currentIndex,
      selectTab: _selectTab,
      child: Scaffold(
        extendBody: onHome,
        body: Stack(
          children: [
            FunetTabTransition(
              index: _currentIndex,
              children: _pages,
            ),
            if (_currentIndex != FunetRootTabs.home)
              Positioned(
                right: 16,
                bottom: omniBottom,
                child: const OmniMicButton(),
              ),
          ],
        ),
        bottomNavigationBar: AnimatedContainer(
          duration: motion,
          curve: FunetMotion.curve(context),
          height: barHeight,
          child: ClipRect(
            child: IgnorePointer(
              ignoring: onHome && !barVisible,
              child: AnimatedOpacity(
                duration: FunetMotion.duration(context, FunetMotion.standard),
                opacity: barVisible ? 1 : 0,
                child: AnimatedSlide(
                  duration: motion,
                  curve: FunetMotion.curve(context),
                  offset: barVisible ? Offset.zero : const Offset(0, 1),
                  child: SafeArea(
                    top: false,
                    child: GlassMainNavigationBar(
                      selectedIndex: _currentIndex,
                      onDestinationSelected: _selectTab,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
