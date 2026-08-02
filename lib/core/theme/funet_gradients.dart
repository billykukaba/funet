import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Gradients premium FUNET — usage rare, jamais agressif.
abstract final class FunetGradients {
  /// Fond d’ambiance sombre (splash / Fusion).
  static const LinearGradient ambientDark = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF0A0E14),
      Color(0xFF05070A),
      FunetColors.black,
    ],
  );

  /// Accent discret sous le wordmark / Jarvis.
  static LinearGradient get brandSoft => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          FunetColorRoles.activeIndicator.withOpacity(0.22),
          FunetColorRoles.activeIndicator.withOpacity(0.04),
          Colors.transparent,
        ],
      );

  /// Surface carte légèrement bleutée.
  static const LinearGradient surfaceLift = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF12161C),
      Color(0xFF0A0C10),
    ],
  );

  /// LIVE badge.
  static const LinearGradient liveBadge = LinearGradient(
    colors: [Color(0xFFE53935), Color(0xFFC62828)],
  );
}
