import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Apparition progressive premium — fade + légère montée, délais échelonnés.
class FunetStaggerAppear extends StatefulWidget {
  const FunetStaggerAppear({
    super.key,
    required this.children,
    this.stepDelay = const Duration(milliseconds: 70),
    this.itemDuration,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.mainAxisSize = MainAxisSize.min,
  });

  final List<Widget> children;
  final Duration stepDelay;
  final Duration? itemDuration;
  final CrossAxisAlignment crossAxisAlignment;
  final MainAxisSize mainAxisSize;

  @override
  State<FunetStaggerAppear> createState() => _FunetStaggerAppearState();
}

class _FunetStaggerAppearState extends State<FunetStaggerAppear>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    final n = widget.children.length.clamp(1, 24);
    final item = widget.itemDuration ?? FunetMotion.medium;
    final totalMs = item.inMilliseconds +
        widget.stepDelay.inMilliseconds * (n - 1) +
        40;
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs.clamp(200, 2800)),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (FunetMotion.reduce(context)) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    final n = widget.children.length;
    final itemMs =
        (widget.itemDuration ?? FunetMotion.medium).inMilliseconds.toDouble();
    final delayMs = widget.stepDelay.inMilliseconds.toDouble();
    final total = _controller.duration?.inMilliseconds.toDouble() ?? 1;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Column(
          crossAxisAlignment: widget.crossAxisAlignment,
          mainAxisSize: widget.mainAxisSize,
          children: [
            for (var i = 0; i < n; i++)
              _StaggerItem(
                progress: reduce
                    ? 1
                    : _itemProgress(
                        _controller.value * total,
                        startMs: i * delayMs,
                        durationMs: itemMs,
                      ),
                child: widget.children[i],
              ),
          ],
        );
      },
    );
  }

  double _itemProgress(
    double elapsedMs, {
    required double startMs,
    required double durationMs,
  }) {
    if (elapsedMs <= startMs) return 0;
    final t = ((elapsedMs - startMs) / durationMs).clamp(0.0, 1.0);
    return FunetMotion.enterCurve.transform(t);
  }
}

class _StaggerItem extends StatelessWidget {
  const _StaggerItem({required this.progress, required this.child});

  final double progress;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final opacity = progress.clamp(0.0, 1.0);
    final dy = (1 - progress) * 12;
    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(0, dy),
        child: child,
      ),
    );
  }
}
