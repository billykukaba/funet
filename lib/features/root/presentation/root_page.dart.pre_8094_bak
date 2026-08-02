import 'package:flutter/material.dart';
import 'package:funet/features/chat/presentation/chat_page.dart';
import 'package:funet/features/flow/presentation/flow_page.dart';
import 'package:funet/features/home/presentation/home_page.dart';
import 'package:funet/features/me/presentation/me_page.dart';
import 'package:funet/features/fusion/presentation/fusion_page.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/navigation/funet_bottom_bar_visibility.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/jarvis/jarvis_mic_button.dart';
import 'package:funet/core/voice/background_voice_service.dart';
import 'package:funet/core/theme/funet_icons.dart';

class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int _currentIndex = 0;
  final _bottomBarVisibility = FunetBottomBarVisibility.instance;

  @override
  void initState() {
    super.initState();
    _bottomBarVisibility.resetForTab(0);
    _bottomBarVisibility.addListener(_onBottomBarVisibilityChanged);

    FunetRootNavigation.register((index) {
      _selectTab(index);
    });
    ContextEngine.instance
        .updateContext(currentScreen: 'home', currentTabIndex: 0);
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
    final pages = [
      const HomePage(),
      const FlowPage(),
      const ChatPage(),
      const FusionPage(),
      const MePage(),
    ];

    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final navBarHeight = 80.0 + bottomInset;
    final barVisible = _bottomBarVisibility.isVisible;
    final jarvisBottom = barVisible ? 90.0 : 20.0;

    return FunetRootScope(
      currentIndex: _currentIndex,
      selectTab: _selectTab,
      child: Scaffold(
        body: Stack(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: KeyedSubtree(
                key: ValueKey(_currentIndex),
                child: pages[_currentIndex],
              ),
            ),
            if (_currentIndex != 0)
              Positioned(
                right: 16,
                bottom: jarvisBottom,
                child: const JarvisMicButton(),
              ),
          ],
        ),
        bottomNavigationBar: AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          height: barVisible ? navBarHeight : 0,
          child: ClipRect(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 220),
              opacity: barVisible ? 1 : 0,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                offset: barVisible ? Offset.zero : const Offset(0, 1),
                child: NavigationBar(
                  selectedIndex: _currentIndex,
                  onDestinationSelected: _selectTab,
                  destinations: [
                    funetNavDestination(
                        symbol: FunetSymbols.home, label: 'Home'),
                    funetNavDestination(
                        symbol: FunetSymbols.flow, label: 'Flow'),
                    funetNavDestination(
                      symbol: Icons.forum_rounded,
                      label: 'Chat',
                      materialIcon: true,
                    ),
                    funetNavDestination(
                      symbol: Icons.call_rounded,
                      label: 'Fusion',
                      materialIcon: true,
                    ),
                    funetNavDestination(symbol: FunetSymbols.me, label: 'Me'),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
