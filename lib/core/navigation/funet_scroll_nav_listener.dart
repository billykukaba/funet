import 'package:flutter/material.dart';
import 'package:funet/core/navigation/funet_bottom_bar_visibility.dart';

/// Relaie le scroll vertical → opacité de la navigation principale (jamais hide).
class FunetScrollNavListener extends StatelessWidget {
  const FunetScrollNavListener({
    super.key,
    required this.enabled,
    required this.child,
  });

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    return NotificationListener<ScrollNotification>(
      onNotification: FunetBottomBarVisibility.instance.handleScrollNotification,
      child: child,
    );
  }
}
