import 'dart:math' as math;

import 'package:flutter/material.dart';

/// ============================================================
/// FUNET — PREMIUM PROFILE / STATUS RING
/// ============================================================
///
/// Anneau officiel FUNET autour des profils/statuts.
///
/// Principes :
/// - bleu FUNET
/// - néon extrêmement contrôlé
/// - halo subtil
/// - contour principal net
/// - aucun effet gaming
/// - rendu premium / luxe
/// - animation optionnelle et très lente
/// ============================================================

class FunetPremiumProfileRing extends StatefulWidget {
  final Widget child;

  /// Diamètre total du composant.
  final double size;

  /// Indique si l'anneau doit être animé.
  final bool animated;

  /// Active le rendu "statut".
  final bool status;

  /// Espace régulier entre l'anneau et la photo.
  final double inset;

  const FunetPremiumProfileRing({
    super.key,
    required this.child,
    this.size = 52,
    this.animated = false,
    this.status = false,
    this.inset = 3.2,
  });

  @override
  State<FunetPremiumProfileRing> createState() =>
      _FunetPremiumProfileRingState();
}

class _FunetPremiumProfileRingState extends State<FunetPremiumProfileRing>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant FunetPremiumProfileRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  /// Un profil fixe ne conserve pas de contrôleur.
  void _syncAnimation() {
    if (!widget.animated) {
      _controller?.dispose();
      _controller = null;
      return;
    }
    _controller ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
    if (!_controller!.isAnimating) {
      _controller!.repeat();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: controller == null
          ? _paint(0, widget.child)
          : AnimatedBuilder(
              animation: controller,
              builder: (context, child) => _paint(controller.value, child),
              child: widget.child,
            ),
    );
  }

  Widget _paint(double progress, Widget? child) {
    return CustomPaint(
      painter: FunetPremiumRingPainter(
        progress: progress,
        animated: widget.animated,
        status: widget.status,
      ),
      child: Padding(
        padding: EdgeInsets.all(widget.inset),
        child: ClipOval(
          child: child,
        ),
      ),
    );
  }
}

class FunetPremiumRingPainter extends CustomPainter {
  final double progress;
  final bool animated;
  final bool status;

  const FunetPremiumRingPainter({
    required this.progress,
    required this.animated,
    required this.status,
  });

  static const Color funetBlue = Color(0xFF168CFF);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final radius = math.min(size.width, size.height) / 2;

    final haloPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..color = funetBlue.withValues(alpha: 0.035)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    canvas.drawCircle(center, radius - 0.8, haloPaint);

    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = funetBlue.withValues(alpha: 0.10)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8);

    canvas.drawCircle(center, radius - 1.7, glowPaint);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65
      ..color = funetBlue
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius - 2.25, ringPaint);

    if (animated && status) {
      final angle = progress * math.pi * 2;
      final accentCenter = Offset(
        center.dx + math.cos(angle) * (radius - 2.25),
        center.dy + math.sin(angle) * (radius - 2.25),
      );
      final accentPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.white.withValues(alpha: 0.72)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2);
      canvas.drawCircle(accentCenter, 1.15, accentPaint);
    }
  }

  @override
  bool shouldRepaint(covariant FunetPremiumRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.animated != animated ||
        oldDelegate.status != status;
  }
}
