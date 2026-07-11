import 'package:flutter/material.dart';
import 'package:funet/features/splash/presentation/funet_splash_page.dart';

/// Shows the opening animation once, then reveals [child] (Home / auth flow).
class FunetSplashGate extends StatefulWidget {
  const FunetSplashGate({super.key, required this.child});

  final Widget child;

  @override
  State<FunetSplashGate> createState() => _FunetSplashGateState();
}

class _FunetSplashGateState extends State<FunetSplashGate> {
  var _splashComplete = false;

  void _onSplashFinished() {
    if (!mounted) return;
    setState(() => _splashComplete = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_splashComplete) {
      return widget.child;
    }

    return FunetSplashPage(onFinished: _onSplashFinished);
  }
}
