import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_icon_tokens.dart';
import 'package:funet/core/icons/funet_nav_icon.dart';

/// Fusion — délègue au FUNET Icon System.
class FunetFusionNavIcon extends StatelessWidget {
  const FunetFusionNavIcon({
    super.key,
    this.size = FunetIconTokens.navIconBox,
    this.active = false,
    @Deprecated('Préférer [active] — la couleur dérive de l’état')
    this.color,
  });

  final double size;
  final bool active;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return FunetNavIcon(
      kind: FunetNavIconKind.fusion,
      active: active,
      size: size,
      color: color,
    );
  }
}
