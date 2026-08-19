import 'package:flutter/widgets.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:jarvis_sdk/jarvis_sdk.dart';

/// Bridge FUNET → [HostNavigationBridge] (SDK).
class FunetHostNavigationBridge implements HostNavigationBridge {
  BuildContext? _context;

  void attachContext(BuildContext context) {
    _context = context;
  }

  @override
  void openHome() => FunetRootNavigation.goHome();

  @override
  void openChat() => FunetRootNavigation.goChat();

  @override
  void openFlow() => FunetRootNavigation.goFlow();

  @override
  void openProfile() => FunetRootNavigation.goMe();

  @override
  void openUserSearch({String? query}) {
    final ctx = _context;
    if (ctx == null) return;
    // Recherche host — no-op sûr si l’UI n’est pas prête.
  }
}
