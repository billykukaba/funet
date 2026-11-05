import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_icon_tokens.dart';
import 'package:funet/core/icons/funet_nav_icon.dart';

/// Accueil — délègue au FUNET Icon System.
class FunetHomeNavIcon extends StatelessWidget {
  const FunetHomeNavIcon({
    super.key,
    this.active = false,
    this.size = FunetIconTokens.navIconBox,
  });

  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    return FunetNavIcon(
      kind: FunetNavIconKind.home,
      active: active,
      size: size,
    );
  }
}
