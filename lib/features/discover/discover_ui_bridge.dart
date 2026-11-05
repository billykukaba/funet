/// FUNET live Discover UI bridge — Phase 2 (navigation + session ops).
library;

import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:funet/core/settings/data/discover_settings_data.dart'
    as discover_settings;
import 'package:funet/features/home/presentation/fullscreen/classement_fullscreen.dart';
import 'package:funet/omni/agents/discover/discover_engine.dart';

/// Wires navigation-only Discover UI actions. Intelligence stays in Core.
class FunetLiveDiscoverBridge implements DiscoverFunetBridge {
  FunetLiveDiscoverBridge(this.context);

  final BuildContext context;

  @override
  void openTrends({String? query}) {
    FunetRootNavigation.goDiscover();
  }

  @override
  void openRankings({String? ranking}) {
    ClassementFullscreen.open(context);
  }

  @override
  void openDiscoverSettings() {
    discover_settings.openDiscoverSettings(context);
  }

  @override
  void openContent({String? contentId}) {
    FunetRootNavigation.goDiscover();
  }

  @override
  void applyCategoryFilter(String category) {
    // Visual filter application can be expanded when feed filter state is live.
  }
}

/// Live session ops — preference map in memory + UI navigation.
class FunetLiveDiscoverSessionOps implements DiscoverSessionOps {
  FunetLiveDiscoverSessionOps(this.context);

  final BuildContext context;
  final Map<String, dynamic> _preferences = {};
  String? activeCategory;

  @override
  Future<bool> openTrends({String? query}) async {
    FunetRootNavigation.goDiscover();
    return true;
  }

  @override
  Future<bool> openRankings({String? ranking, String? period}) async {
    ClassementFullscreen.open(context);
    return true;
  }

  @override
  Future<bool> openDiscoverSettings() async {
    discover_settings.openDiscoverSettings(context);
    return true;
  }

  @override
  Future<bool> openContent({String? contentId}) async {
    FunetRootNavigation.goDiscover();
    return true;
  }

  @override
  Future<bool> applyCategoryFilter(String category) async {
    activeCategory = category;
    return true;
  }

  @override
  Future<bool> removeCategoryFilter(String category) async {
    if (activeCategory == category) activeCategory = null;
    return true;
  }

  @override
  Future<Map<String, dynamic>> readPreferences() async =>
      Map<String, dynamic>.from(_preferences);

  @override
  Future<bool> updatePreferences(Map<String, dynamic> updates) async {
    _preferences.addAll(updates);
    return true;
  }
}

/// Attach live bridge + session ops when a Discover BuildContext is available.
void attachFunetDiscoverBridge(BuildContext context) {
  DiscoverBridgeHost.live = FunetLiveDiscoverBridge(context);
  DiscoverSessionOpsHost.live = FunetLiveDiscoverSessionOps(context);
}

void detachFunetDiscoverBridge() {
  DiscoverBridgeHost.live = null;
  DiscoverSessionOpsHost.live = null;
}
