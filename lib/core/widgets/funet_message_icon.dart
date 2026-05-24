import 'package:flutter/material.dart';

/// Official FUNET messaging icon from uploaded asset.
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
      child: Image.asset(
        assetPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, __, ___) => Icon(
          Icons.forum_outlined,
          size: size,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
