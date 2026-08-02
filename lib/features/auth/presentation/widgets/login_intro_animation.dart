import 'package:flutter/material.dart';
import 'package:funet/core/widgets/funet_stagger_appear.dart';

/// Nouvelle intro login premium — remplace l’ancienne scène avatar/sac.
///
/// Révèle progressivement [children] (logo → champs → actions).
class LoginIntroAnimation extends StatelessWidget {
  const LoginIntroAnimation({
    super.key,
    required this.children,
    this.stepDelay = const Duration(milliseconds: 75),
  });

  final List<Widget> children;
  final Duration stepDelay;

  @override
  Widget build(BuildContext context) {
    return FunetStaggerAppear(
      stepDelay: stepDelay,
      children: children,
    );
  }
}
