import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Corps d’onglets principaux — état conservé + transition premium discrète.
class FunetTabTransition extends StatefulWidget {
  const FunetTabTransition({
    super.key,
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  State<FunetTabTransition> createState() => _FunetTabTransitionState();
}

class _FunetTabTransitionState extends State<FunetTabTransition> {
  double _opacity = 1;
  double _scale = 1;

  @override
  void didUpdateWidget(covariant FunetTabTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    if (FunetMotion.reduce(context)) return;

    setState(() {
      _opacity = 0.92;
      _scale = 0.994;
    });
    Future<void>.delayed(FunetMotion.fast, () {
      if (!mounted) return;
      setState(() {
        _opacity = 1;
        _scale = 1;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final duration = FunetMotion.duration(context, FunetMotion.standard);
    final curve = FunetMotion.curve(context);
    return AnimatedOpacity(
      opacity: _opacity,
      duration: duration,
      curve: curve,
      child: AnimatedScale(
        scale: _scale,
        duration: duration,
        curve: curve,
        child: IndexedStack(
          index: widget.index,
          sizing: StackFit.expand,
          children: widget.children,
        ),
      ),
    );
  }
}
