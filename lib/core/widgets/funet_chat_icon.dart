import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_icon_tokens.dart';
import 'package:funet/core/icons/glyphs/funet_chat_glyph_painter.dart';

/// Icône Chat / Messages — glyphe FUNET original (CustomPainter).
///
/// Indépendante de la logique métier Chat.
class FunetChatIcon extends StatelessWidget {
  const FunetChatIcon({
    super.key,
    this.size = FunetIconTokens.navIconBox,
    this.active = false,
    this.activeColor,
    this.inactiveColor,
    this.activeDotColor = Colors.white,
    this.inactiveDotColor,
    this.strokeWidth,
    this.semanticLabel = 'Messages',
  });

  final double size;
  final bool active;

  final Color? activeColor;
  final Color? inactiveColor;
  final Color activeDotColor;
  final Color? inactiveDotColor;
  final double? strokeWidth;
  final String semanticLabel;

  /// Compat — tokens système.
  static Color get funetBlue => FunetIconTokens.iconActiveColor;
  static Color get inactiveColorToken => FunetIconTokens.iconInactiveColor;

  Color get iconColor => FunetIconTokens.colorFor(active: active);

  @override
  Widget build(BuildContext context) {
    final resolvedActive = activeColor ?? FunetIconTokens.iconActiveColor;
    final resolvedInactive = inactiveColor ?? FunetIconTokens.iconInactiveColor;
    final resolvedInactiveDots =
        inactiveDotColor ?? FunetIconTokens.iconInactiveColor;

    return Semantics(
      label: semanticLabel,
      selected: active,
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: FunetChatGlyphPainter(
          active: active,
          activeColor: resolvedActive,
          inactiveColor: resolvedInactive,
          activeDotColor: activeDotColor,
          inactiveDotColor: resolvedInactiveDots,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}
