import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:funet/core/chat/themes/funet_chat_theme.dart';

/// Résolution palette bulle — translucide, teintée par l’ambiance, lisible.
///
/// L’adaptation est **lente** (via [ambientBlend] 0..1 fourni par le store),
/// jamais un clignotement frame-par-frame du fond animé.
@immutable
class FunetBubblePalette {
  const FunetBubblePalette({
    required this.fill,
    required this.border,
    required this.text,
    required this.sheenTop,
    required this.sheenBottom,
    required this.rimHighlight,
    required this.scrim,
  });

  final Color fill;
  final Color border;
  final Color text;
  final Color sheenTop;
  final Color sheenBottom;
  final Color rimHighlight;
  final Color scrim;

  /// Construit une surface qui absorbe subtilement l’ambiance du thème.
  static FunetBubblePalette resolve({
    required FunetChatTheme theme,
    required bool mine,
    required double ambientBlend,
  }) {
    final style = theme.bubble;
    final accent = theme.accent;
    final atm = style.atmosphere;
    final mood = Color.lerp(
      atm.isNotEmpty ? atm.first : accent,
      accent,
      0.35,
    )!;

    // Influence ambiance très faible (élégance > spectacle).
    final influence = (0.10 + 0.08 * ambientBlend.clamp(0.0, 1.0))
        .clamp(0.08, 0.20);

    Color baseFill = mine ? style.sentFill : style.receivedFill;
    Color baseBorder = mine ? style.sentBorder : style.receivedBorder;
    Color baseText = mine ? style.sentText : style.receivedText;

    // Jamais opaque : plafonner l’alpha du fill.
    baseFill = _capAlpha(baseFill, mine ? 0.52 : 0.48, mine ? 0.28 : 0.22);

    // Teinte d’ambiance (absorbée, pas plaquée).
    final tinted = Color.alphaBlend(
      mood.withOpacity(influence * (mine ? 1.15 : 0.85)),
      baseFill,
    );

    // Lisibilité : scrim local selon luminance du fond thème.
    final lum = style.backdropLuminance;
    Color fill = tinted;
    Color text = baseText;
    Color scrim;

    if (lum > 0.55) {
      // Fond clair → surface un peu plus dense / froide pour le contraste.
      fill = Color.alphaBlend(
        (mine ? accent : Colors.white).withOpacity(mine ? 0.10 : 0.22),
        fill,
      );
      scrim = Colors.white.withOpacity(0.10);
      if (text.computeLuminance() > 0.75 && !mine) {
        text = const Color(0xFF111827);
      }
    } else if (lum < 0.25) {
      // Fond sombre → légère luminosité interne.
      fill = Color.alphaBlend(Colors.white.withOpacity(0.08), fill);
      scrim = Colors.black.withOpacity(0.12);
      if (text.computeLuminance() < 0.35) {
        text = const Color(0xFFF5F7FA);
      }
    } else {
      scrim = Colors.black.withOpacity(0.06);
    }

    // Sent : un peu plus chromatique / lumineux, toujours translucide.
    if (mine) {
      fill = Color.alphaBlend(accent.withOpacity(0.14), fill);
      fill = _capAlpha(fill, 0.55, 0.30);
    }

    final border = Color.lerp(
      baseBorder,
      Colors.white.withOpacity(theme.isDark ? 0.28 : 0.35),
      0.25,
    )!;

    final sheenTop = Colors.white.withOpacity(theme.isDark ? 0.10 : 0.16);
    final sheenBottom = Colors.black.withOpacity(theme.isDark ? 0.10 : 0.05);
    final rim = Colors.white.withOpacity(theme.isDark ? 0.22 : 0.28);

    return FunetBubblePalette(
      fill: fill,
      border: _capAlpha(border, 0.45, 0.12),
      text: text,
      sheenTop: sheenTop,
      sheenBottom: sheenBottom,
      rimHighlight: rim,
      scrim: scrim,
    );
  }

  static Color _capAlpha(Color c, double maxA, double minA) {
    final a = c.opacity.clamp(minA, maxA);
    return c.withOpacity(a);
  }

  static FunetBubblePalette lerp(FunetBubblePalette a, FunetBubblePalette b, double t) {
    return FunetBubblePalette(
      fill: Color.lerp(a.fill, b.fill, t)!,
      border: Color.lerp(a.border, b.border, t)!,
      text: Color.lerp(a.text, b.text, t)!,
      sheenTop: Color.lerp(a.sheenTop, b.sheenTop, t)!,
      sheenBottom: Color.lerp(a.sheenBottom, b.sheenBottom, t)!,
      rimHighlight: Color.lerp(a.rimHighlight, b.rimHighlight, t)!,
      scrim: Color.lerp(a.scrim, b.scrim, t)!,
    );
  }
}

/// Blend ambiance lent (0→1) dérivé du thème — pas du painter frame-par-frame.
double funetAmbientBlendFor(FunetChatTheme theme, double phase) {
  // Oscillation très lente pour micro-variation élégante.
  final wave = (0.5 + 0.5 * (phase % 1.0));
  return lerpDouble(0.35, 0.85, wave * 0.4 + theme.bubble.backdropLuminance * 0.3)!
      .clamp(0.0, 1.0);
}
