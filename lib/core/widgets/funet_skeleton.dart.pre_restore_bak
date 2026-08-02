import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';

/// Skeleton shimmer discret pour listes / profils / publications.
class FunetSkeleton extends StatefulWidget {
  const FunetSkeleton({
    super.key,
    this.width,
    this.height = 14,
    this.borderRadius,
    this.circle = false,
  });

  const FunetSkeleton.circle({
    super.key,
    required double size,
  })  : width = size,
        height = size,
        borderRadius = null,
        circle = true;

  final double? width;
  final double height;
  final BorderRadius? borderRadius;
  final bool circle;

  @override
  State<FunetSkeleton> createState() => _FunetSkeletonState();
}

class _FunetSkeletonState extends State<FunetSkeleton>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (FunetMotion.reduce(context)) {
      _controller?.dispose();
      _controller = null;
      return;
    }
    _controller ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.circle
        ? BorderRadius.circular(999)
        : (widget.borderRadius ?? FunetRadius.inputBorder);
    final base = Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: FunetColorRoles.neutralSurfaceStrong,
        borderRadius: radius,
      ),
    );

    final c = _controller;
    if (c == null) return base;

    return AnimatedBuilder(
      animation: c,
      builder: (context, child) {
        final t = c.value;
        final wave = (t < 0.5) ? t * 2 : (1 - t) * 2;
        return Opacity(
          opacity: 0.45 + 0.4 * wave,
          child: child,
        );
      },
      child: base,
    );
  }
}

/// Carte skeleton publication.
class FunetPublicationSkeleton extends StatelessWidget {
  const FunetPublicationSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FunetSkeleton.circle(size: 40),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FunetSkeleton(width: 120, height: 12),
                    SizedBox(height: 8),
                    FunetSkeleton(width: 80, height: 10),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          FunetSkeleton(height: 180),
          SizedBox(height: 12),
          FunetSkeleton(width: 200, height: 12),
        ],
      ),
    );
  }
}
