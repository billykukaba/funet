import 'package:flutter/material.dart';
import 'package:funet/features/home/presentation/theme/home_visual_intelligence.dart';

/// Propage les tokens Visual Intelligence aux descendants (carte publication).
class HomeVisualScope extends InheritedWidget {
  const HomeVisualScope({
    super.key,
    required this.tokens,
    required super.child,
  });

  final HomeVisualTokens tokens;

  static HomeVisualTokens of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<HomeVisualScope>();
    return scope?.tokens ?? HomeVisualTokens.base;
  }

  static HomeVisualTokens maybeOf(BuildContext context) {
    final scope = context
        .getElementForInheritedWidgetOfExactType<HomeVisualScope>()
        ?.widget as HomeVisualScope?;
    return scope?.tokens ?? HomeVisualTokens.base;
  }

  @override
  bool updateShouldNotify(HomeVisualScope oldWidget) {
    return oldWidget.tokens.kind != tokens.kind ||
        oldWidget.tokens.neonIntensity != tokens.neonIntensity ||
        oldWidget.tokens.depthIntensity != tokens.depthIntensity;
  }
}
