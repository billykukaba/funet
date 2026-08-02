import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Per-area customizable backgrounds (color, dégradé, image, vidéo future).
enum FunetBackgroundScope {
  global,
  home,
  flow,
  chat,
  fusion,
  profile,
  settings,
}

enum FunetBackgroundKind {
  solid,
  gradient,
  image,
  video,
}

class FunetBackgroundConfig {
  const FunetBackgroundConfig({
    this.kind = FunetBackgroundKind.solid,
    this.solidColor,
    this.gradientColors,
    this.wallpaperUrl,
    this.customImageBytes,
    this.videoUrl,
    this.scrimOpacity = 0.45,
  });

  final FunetBackgroundKind kind;
  final Color? solidColor;
  final List<Color>? gradientColors;
  final String? wallpaperUrl;
  final Uint8List? customImageBytes;

  /// Préparé pour fond vidéo — lecteur branchable plus tard.
  final String? videoUrl;
  final double scrimOpacity;

  bool get hasVisual =>
      solidColor != null ||
      (gradientColors != null && gradientColors!.length >= 2) ||
      wallpaperUrl != null ||
      customImageBytes != null ||
      (videoUrl != null && videoUrl!.isNotEmpty);

  FunetBackgroundConfig copyWith({
    FunetBackgroundKind? kind,
    Color? solidColor,
    List<Color>? gradientColors,
    String? wallpaperUrl,
    Uint8List? customImageBytes,
    String? videoUrl,
    double? scrimOpacity,
    bool clearWallpaper = false,
    bool clearCustom = false,
    bool clearGradient = false,
    bool clearVideo = false,
  }) {
    return FunetBackgroundConfig(
      kind: kind ?? this.kind,
      solidColor: solidColor ?? this.solidColor,
      gradientColors:
          clearGradient ? null : (gradientColors ?? this.gradientColors),
      wallpaperUrl: clearWallpaper ? null : (wallpaperUrl ?? this.wallpaperUrl),
      customImageBytes:
          clearCustom ? null : (customImageBytes ?? this.customImageBytes),
      videoUrl: clearVideo ? null : (videoUrl ?? this.videoUrl),
      scrimOpacity: scrimOpacity ?? this.scrimOpacity,
    );
  }
}

/// Presets muraux (démo réseau).
abstract final class FunetWallpaperPresets {
  static const presets = [
    ('Aucun', null),
    ('Obsidienne', 'https://picsum.photos/id/10/1200/2000'),
    ('Luxe doré', 'https://picsum.photos/id/28/1200/2000'),
    ('Futur', 'https://picsum.photos/id/15/1200/2000'),
    ('Minimal', 'https://picsum.photos/id/11/1200/2000'),
  ];

  static const chatGradients = <(String, List<Color>)>[
    (
      'Nuit FUNET',
      [Color(0xFF0B0F14), Color(0xFF15202B)],
    ),
    (
      'Bleu profond',
      [Color(0xFF061525), Color(0xFF0A3A6B)],
    ),
    (
      'Encre',
      [Color(0xFF101010), Color(0xFF1C1C1C)],
    ),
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
    if (local.hasVisual) return local;
    final global = configFor(FunetBackgroundScope.global);
    if (global.hasVisual) return global;
    // Défaut immersif Chat : dégradé sombre lisible avec bulles premium.
    if (scope == FunetBackgroundScope.chat) {
      return const FunetBackgroundConfig(
        kind: FunetBackgroundKind.gradient,
        gradientColors: [
          Color(0xFF0B1220),
          Color(0xFF05070A),
          Color(0xFF020406),
        ],
        scrimOpacity: 0.2,
      );
    }
    return global;
  }

  void setSolidColor(FunetBackgroundScope scope, Color color) {
    _configs[scope] = FunetBackgroundConfig(
      kind: FunetBackgroundKind.solid,
      solidColor: color,
      scrimOpacity: 0.2,
    );
    notifyListeners();
  }

  void setGradient(FunetBackgroundScope scope, List<Color> colors) {
    _configs[scope] = FunetBackgroundConfig(
      kind: FunetBackgroundKind.gradient,
      gradientColors: List<Color>.from(colors),
      scrimOpacity: 0.15,
    );
    notifyListeners();
  }

  void setWallpaper(FunetBackgroundScope scope, String? url) {
    final prev = configFor(scope);
    _configs[scope] = prev.copyWith(
      kind: FunetBackgroundKind.image,
      wallpaperUrl: url,
      clearCustom: true,
      clearGradient: true,
      clearVideo: true,
      scrimOpacity: 0.5,
    );
    notifyListeners();
  }

  void setCustomImage(FunetBackgroundScope scope, Uint8List bytes) {
    _configs[scope] = FunetBackgroundConfig(
      kind: FunetBackgroundKind.image,
      customImageBytes: bytes,
      scrimOpacity: 0.45,
    );
    notifyListeners();
  }

  /// Fond vidéo (URL) — l’UI peut l’afficher dès qu’un lecteur est branché.
  void setVideoUrl(FunetBackgroundScope scope, String? url) {
    _configs[scope] = FunetBackgroundConfig(
      kind: FunetBackgroundKind.video,
      videoUrl: url,
      scrimOpacity: 0.55,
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
