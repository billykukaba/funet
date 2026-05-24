import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:funet/features/chat/presentation/chat_page.dart';
import 'package:funet/features/flow/presentation/flow_page.dart';
import 'package:funet/features/home/presentation/home_page.dart';
import 'package:funet/features/me/presentation/me_page.dart';
import 'package:funet/features/fusion/presentation/fusion_page.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';

class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    FunetRootNavigation.register((index) => setState(() => _currentIndex = index));
  }

  @override
  void dispose() {
    FunetRootNavigation.unregister();
    super.dispose();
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

    final hideNavigation = _currentIndex == 1 || _currentIndex == 2;

    return FunetRootScope(
      currentIndex: _currentIndex,
      selectTab: (index) => setState(() => _currentIndex = index),
      child: Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: pages[_currentIndex],
        ),
      ),
      bottomNavigationBar: hideNavigation
          ? null
          : NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) =>
                  setState(() => _currentIndex = index),
              destinations: [
                const NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home),
                    label: 'Home'),
                const NavigationDestination(
                    icon: Icon(Icons.play_circle_outline),
                    selectedIcon: Icon(Icons.play_circle_fill),
                    label: 'Flow'),
                const NavigationDestination(
                    icon: Icon(CupertinoIcons.paperplane),
                    selectedIcon: Icon(CupertinoIcons.paperplane),
                    label: 'Chat'),
                const NavigationDestination(
                    icon: Icon(Icons.hub_outlined),
                    selectedIcon: Icon(Icons.hub),
                    label: 'Fusion'),
                const NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: 'Me'),
              ],
            ),
      ),
    );
  }
}
