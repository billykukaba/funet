import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_brand_accents.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';

/// Anneau bleu FUNET autour d’un contenu Story / Statut.
///
/// Peint en **foreground** pour rester visible. Indépendant du vert Online.
class FunetStoryRing extends StatefulWidget {
  const FunetStoryRing({
    super.key,
    required this.child,
    this.borderRadius,
    this.strokeWidth = FunetBrandAccents.storyStroke,
    this.emphasized = false,
    this.animateEmphasis = true,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final double strokeWidth;
  final bool emphasized;
  final bool animateEmphasis;

  @override
  State<FunetStoryRing> createState() => _FunetStoryRingState();
}

class _FunetStoryRingState extends State<FunetStoryRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (widget.emphasized && widget.animateEmphasis) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncPulse());
    }
  }

  @override
  void didUpdateWidget(covariant FunetStoryRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.emphasized != widget.emphasized) {
      _syncPulse();
    }
  }

  void _syncPulse() {
    if (!mounted) return;
    if (FunetMotion.reduce(context) || !widget.animateEmphasis) {
      _pulse.value = widget.emphasized ? 1 : 0;
      return;
    }
    if (widget.emphasized) {
      _pulse.forward(from: 0);
    } else {
      _pulse.reverse();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius =
        widget.borderRadius ?? BorderRadius.circular(FunetRadius.m);
    final reduce = FunetMotion.reduce(context);

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final t = reduce
            ? (widget.emphasized ? 1.0 : 0.0)
            : Curves.easeOutCubic.transform(_pulse.value);
        // Bleu FUNET plein — toujours lisible sur fond sombre.
        final opacity = 0.88 + 0.12 * t;

        return CustomPaint(
          foregroundPainter: _StoryRingPainter(
            color: FunetBrandAccents.blue.withOpacity(opacity),
            strokeWidth: widget.strokeWidth + (t * 0.35),
            borderRadius: radius,
          ),
          child: child,
        );
      },
      child: ClipRRect(
        borderRadius: radius,
        child: widget.child,
      ),
    );
  }
}

class _StoryRingPainter extends CustomPainter {
  _StoryRingPainter({
    required this.color,
    required this.strokeWidth,
    required this.borderRadius,
  });

  final Color color;
  final double strokeWidth;
  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final inset = strokeWidth / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final rrect = borderRadius.toRRect(rect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..isAntiAlias = true
      ..strokeJoin = StrokeJoin.round;
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _StoryRingPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.borderRadius != borderRadius;
  }
}
