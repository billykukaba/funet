import 'package:flutter/material.dart';

/// Asset PNG messaging — conservé pour usages bitmap / branding.
///
/// **Navigation Chat** : préférer [FunetXMessageGlyph] (bulle Telegram).
/// Ce PNG reste disponible si un rendu bitmap exact est requis.
class FunetMessageIcon extends StatelessWidget {
  const FunetMessageIcon({
    super.key,
    this.size = 24,
    this.semanticLabel = 'FUNET Chat',
  });

  final double size;
  final String semanticLabel;

  static const assetPath = 'assets/icons/funet_message_icon.png';

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: SizedBox(
        width: size,
        height: size,
        child: Image.asset(
          assetPath,
          width: size,
          height: size,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          gaplessPlayback: true,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
