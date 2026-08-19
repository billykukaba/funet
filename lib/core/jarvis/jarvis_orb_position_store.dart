import 'package:flutter/material.dart';

/// Position de l’orb JARVIS flottante (session + mémoire process).
abstract final class JarvisOrbPositionStore {
  static Offset? _offset;

  static Offset? get offset => _offset;

  static void save(Offset offset) => _offset = offset;

  /// Clamp dans la zone utile (hors SafeArea / nav).
  static Offset clampToSafeArea({
    required Size screen,
    required EdgeInsets padding,
    required Size orbSize,
    required Offset desired,
    double bottomChrome = 72,
  }) {
    final minX = padding.left + 8;
    final minY = padding.top + 8;
    final maxX = screen.width - padding.right - orbSize.width - 8;
    final maxY =
        screen.height - padding.bottom - bottomChrome - orbSize.height - 8;
    return Offset(
      desired.dx.clamp(minX, maxX > minX ? maxX : minX),
      desired.dy.clamp(minY, maxY > minY ? maxY : minY),
    );
  }
}
