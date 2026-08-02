import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_motion.dart';

enum FunetLoaderSize { compact, medium, large }

/// Loader circulaire bleu FUNET (remplace CircularProgressIndicator générique).
class FunetLoader extends StatefulWidget {
  const FunetLoader({
    super.key,
    this.size = FunetLoaderSize.medium,
    this.color = FunetColors.logoBlue,
  });

  const FunetLoader.compact({super.key, this.color = FunetColors.logoBlue})
      : size = FunetLoaderSize.compact;

  const FunetLoader.medium({super.key, this.color = FunetColors.logoBlue})
      : size = FunetLoaderSize.medium;

  final FunetLoaderSize size;
  final Color color;

  double get _dimension => switch (size) {
        FunetLoaderSize.compact => 18,
        FunetLoaderSize.medium => 28,
        FunetLoaderSize.large => 40,
      };

  double get _stroke => switch (size) {
        FunetLoaderSize.compact => 2,
        FunetLoaderSize.medium => 2.5,
        FunetLoaderSize.large => 3,
      };

  @override
  State<FunetLoader> createState() => _FunetLoaderState();
}

class _FunetLoaderState extends State<FunetLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: FunetMotion.pulse,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget._dimension;
    return SizedBox(
      width: d,
      height: d,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _FunetLoaderPainter(
              progress: _controller.value,
              color: widget.color,
              strokeWidth: widget._stroke,
            ),
          );
        },
      ),
    );
  }
}

class _FunetLoaderPainter extends CustomPainter {
  _FunetLoaderPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final track = Paint()
      ..color = color.withOpacity(0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, track);

    final sweep = math.pi * 1.35;
    final start = progress * math.pi * 2;
    final arc = Paint()
      ..shader = SweepGradient(
        startAngle: start,
        endAngle: start + sweep,
        colors: [color.withOpacity(0.15), color],
        transform: GradientRotation(start - math.pi / 2),
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start - math.pi / 2,
      sweep,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _FunetLoaderPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
