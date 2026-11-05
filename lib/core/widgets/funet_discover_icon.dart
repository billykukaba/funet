import 'package:flutter/material.dart';
import 'package:funet/core/icons/funet_icon_tokens.dart';
import 'package:funet/core/icons/funet_nav_icon.dart';

/// Découvrir — délègue au FUNET Icon System.
class FunetDiscoverIcon extends StatelessWidget {
  const FunetDiscoverIcon({
    super.key,
    this.size = FunetIconTokens.navIconBox,
    this.active = false,
  });

  final double size;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return FunetNavIcon(
      kind: FunetNavIconKind.discover,
      active: active,
      size: size,
    );
  }
}
