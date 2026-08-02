import 'package:flutter/material.dart';

/// Official FUNET messaging icon — exact uploaded PNG asset only.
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
