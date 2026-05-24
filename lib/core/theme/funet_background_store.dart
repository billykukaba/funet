import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Per-area customizable backgrounds (color + wallpaper).
enum FunetBackgroundScope {
  global,
  home,
  flow,
  chat,
  fusion,
  profile,
  settings,
}

class FunetBackgroundConfig {
  const FunetBackgroundConfig({
    this.solidColor,
    this.wallpaperUrl,
    this.customImageBytes,
  });

  final Color? solidColor;
  final String? wallpaperUrl;
  final Uint8List? customImageBytes;

  FunetBackgroundConfig copyWith({
    Color? solidColor,
    String? wallpaperUrl,
    Uint8List? customImageBytes,
    bool clearWallpaper = false,
    bool clearCustom = false,
  }) {
    return FunetBackgroundConfig(
      solidColor: solidColor ?? this.solidColor,
      wallpaperUrl: clearWallpaper ? null : (wallpaperUrl ?? this.wallpaperUrl),
      customImageBytes:
          clearCustom ? null : (customImageBytes ?? this.customImageBytes),
    );
  }
}

/// Preset luxury wallpapers (network URLs for demo).
abstract final class FunetWallpaperPresets {
  static const presets = [
    ('Aucun', null),
    ('Obsidienne', 'https://picsum.photos/id/10/1200/2000'),
    ('Luxe doré', 'https://picsum.photos/id/28/1200/2000'),
    ('Futur', 'https://picsum.photos/id/15/1200/2000'),
    ('Minimal', 'https://picsum.photos/id/11/1200/2000'),
  ];
}

class FunetBackgroundStore extends ChangeNotifier {
  FunetBackgroundStore._();
  static final FunetBackgroundStore instance = FunetBackgroundStore._();

  final Map<FunetBackgroundScope, FunetBackgroundConfig> _configs = {};

  FunetBackgroundConfig configFor(FunetBackgroundScope scope) {
    return _configs[scope] ??
        _configs[FunetBackgroundScope.global] ??
        const FunetBackgroundConfig();
  }

  FunetBackgroundConfig resolved(FunetBackgroundScope scope) {
    final local = configFor(scope);
    if (local.solidColor != null ||
        local.wallpaperUrl != null ||
        local.customImageBytes != null) {
      return local;
    }
    return configFor(FunetBackgroundScope.global);
  }

  void setSolidColor(FunetBackgroundScope scope, Color color) {
    final prev = configFor(scope);
    _configs[scope] = prev.copyWith(
      solidColor: color,
      clearWallpaper: true,
      clearCustom: true,
    );
    notifyListeners();
  }

  void setWallpaper(FunetBackgroundScope scope, String? url) {
    final prev = configFor(scope);
    _configs[scope] = prev.copyWith(
      wallpaperUrl: url,
      clearCustom: true,
    );
    notifyListeners();
  }

  void setCustomImage(FunetBackgroundScope scope, Uint8List bytes) {
    final prev = configFor(scope);
    _configs[scope] = prev.copyWith(
      customImageBytes: bytes,
      clearWallpaper: true,
    );
    notifyListeners();
  }

  void applyToAll(FunetBackgroundScope source) {
    final cfg = configFor(source);
    for (final s in FunetBackgroundScope.values) {
      if (s != FunetBackgroundScope.global) {
        _configs[s] = cfg;
      }
    }
    _configs[FunetBackgroundScope.global] = cfg;
    notifyListeners();
  }

  void reset(FunetBackgroundScope scope) {
    _configs.remove(scope);
    notifyListeners();
  }
}
