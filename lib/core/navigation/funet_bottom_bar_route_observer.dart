import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_bottom_bar_visibility.dart';

/// Masque / réaffiche la barre principale lors des pages internes (push/pop).
class FunetBottomBarRouteObserver extends NavigatorObserver {
  FunetBottomBarRouteObserver._();

  static final FunetBottomBarRouteObserver instance =
      FunetBottomBarRouteObserver._();

  bool _isInternalPage(Route<dynamic> route) {
    return route is PageRoute && route.opaque;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (previousRoute == null) return;
    if (_isInternalPage(route)) {
      FunetBottomBarVisibility.instance.enterInternalPage();
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_isInternalPage(route)) {
      FunetBottomBarVisibility.instance.exitInternalPage();
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (_isInternalPage(route)) {
      FunetBottomBarVisibility.instance.exitInternalPage();
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute != null && _isInternalPage(oldRoute)) {
      FunetBottomBarVisibility.instance.exitInternalPage();
    }
    if (newRoute != null && _isInternalPage(newRoute)) {
      FunetBottomBarVisibility.instance.enterInternalPage();
    }
  }
}
