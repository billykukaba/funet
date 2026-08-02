import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Trois points animés (Jarvis / chat). Respecte Reduce Motion.
class FunetTypingDots extends StatefulWidget {
  const FunetTypingDots({
    super.key,
    this.size = 6,
    this.color = FunetColorRoles.secondaryText,
    this.cycle = const Duration(milliseconds: 800),
  });

  final double size;
  final Color color;
  final Duration cycle;

  @override
  State<FunetTypingDots> createState() => _FunetTypingDotsState();
}

class _FunetTypingDotsState extends State<FunetTypingDots>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = FunetMotion.reduce(context);
    if (reduce) {
      _controller?.dispose();
      _controller = null;
      return;
    }
    _controller ??= AnimationController(vsync: this, duration: widget.cycle)
      ..repeat();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    if (c == null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) SizedBox(width: widget.size * 0.55),
            _dot(1),
          ],
        ],
      );
    }

    return AnimatedBuilder(
      animation: c,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) SizedBox(width: widget.size * 0.55),
              _dot(_opacityFor(i, c.value)),
            ],
          ],
        );
      },
    );
  }

  double _opacityFor(int index, double t) {
    final phase = (t + index / 3) % 1.0;
    if (phase < 0.33) return 1;
    if (phase < 0.66) return 0.55;
    return 0.25;
  }

  Widget _dot(double opacity) {
    return Opacity(
      opacity: opacity.clamp(0.2, 1),
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
