import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_brand_accents.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';

export 'package:funet/core/theme/funet_brand_accents.dart'
    show FunetBrandAccents, FunetCornerAccentStyle, FunetCornerAccentStyleX;

/// Quatre accents en « L » aux coins — signature publication / Live FUNET.
///
/// Jamais un cadre complet : uniquement les coins, traits fins + halo néon.
class FunetPublicationCornerAccent extends StatefulWidget {
  const FunetPublicationCornerAccent({
    super.key,
    required this.child,
    this.borderRadius,
    this.strokeWidth = FunetBrandAccents.cornerStroke,
    this.animateAppear = true,
    this.emphasized = false,
    this.showCorners = true,
    this.style = FunetCornerAccentStyle.publicationNeon,
    this.color,
    this.glowColor,
  });

  final Widget child;
  final BorderRadius? borderRadius;
  final double strokeWidth;
  final bool animateAppear;
  final bool emphasized;
  final bool showCorners;

  /// Style prédéfini (publication néon / live rouge).
  final FunetCornerAccentStyle style;

  /// Override optionnel de la couleur de trait.
  final Color? color;

  /// Override optionnel du halo.
  final Color? glowColor;

  @override
  State<FunetPublicationCornerAccent> createState() =>
      _FunetPublicationCornerAccentState();
}

class _FunetPublicationCornerAccentState
    extends State<FunetPublicationCornerAccent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _appear;

  @override
  void initState() {
    super.initState();
    _appear = AnimationController(
      vsync: this,
      duration: FunetMotion.medium,
      value: widget.animateAppear ? 0 : 1,
    );
    if (widget.animateAppear) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (FunetMotion.reduce(context)) {
          _appear.value = 1;
          return;
        }
        _appear.forward();
      });
    }
  }

  @override
  void dispose() {
    _appear.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant FunetPublicationCornerAccent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.showCorners && widget.showCorners) {
      if (widget.animateAppear && !FunetMotion.reduce(context)) {
        _appear.forward(from: 0);
      } else {
        _appear.value = 1;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ??
        BorderRadius.circular(FunetRadius.image);
    final reduce = FunetMotion.reduce(context);
    final stroke = widget.color ??
        widget.style.strokeColor ??
        FunetBrandAccents.blue;
    final glow = widget.glowColor ??
        widget.style.glowColor ??
        FunetBrandAccents.blueGlow;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: widget.showCorners ? 1 : 0),
      duration: reduce ? Duration.zero : FunetMotion.fast,
      curve: FunetMotion.enterCurve,
      builder: (context, cornerVis, child) {
        return AnimatedBuilder(
          animation: _appear,
          builder: (context, _) {
            final t =
                reduce ? 1.0 : Curves.easeOutCubic.transform(_appear.value);
            final intensity = (0.78 + 0.22 * t) *
                (widget.emphasized ? 1.0 : 0.95) *
                cornerVis;

            return CustomPaint(
              foregroundPainter: _CornerAccentPainter(
                color: stroke.withOpacity(intensity.clamp(0.0, 1.0)),
                glowColor: glow.withOpacity((intensity * 0.85).clamp(0.0, 1.0)),
                strokeWidth: widget.strokeWidth,
                borderRadius: radius,
                progress: t * cornerVis,
              ),
              child: child,
            );
          },
        );
      },
      child: widget.child,
    );
  }
}

class _CornerAccentPainter extends CustomPainter {
  _CornerAccentPainter({
    required this.color,
    required this.glowColor,
    required this.strokeWidth,
    required this.borderRadius,
    required this.progress,
  });

  final Color color;
  final Color glowColor;
  final double strokeWidth;
  final BorderRadius borderRadius;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.01 || size.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final glow = Paint()
      ..color = glowColor
      ..strokeWidth = strokeWidth + 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.2);

    final inset = FunetBrandAccents.cornerInset + strokeWidth / 2;
    final minSide = math.min(size.width, size.height);
    final len = FunetBrandAccents.cornerLengthFor(minSide) * progress;

    final tl = borderRadius.topLeft.x.clamp(0.0, minSide / 2);
    final tr = borderRadius.topRight.x.clamp(0.0, minSide / 2);
    final bl = borderRadius.bottomLeft.x.clamp(0.0, minSide / 2);
    final br = borderRadius.bottomRight.x.clamp(0.0, minSide / 2);

    final left = inset;
    final top = inset;
    final right = size.width - inset;
    final bottom = size.height - inset;

    void drawCorner(Path path) {
      canvas.drawPath(path, glow);
      canvas.drawPath(path, paint);
    }

    // Coin haut-gauche
    final pTl = Path()
      ..moveTo(left, top + len)
      ..lineTo(left, top + tl);
    if (tl > 0.5) {
      pTl.arcToPoint(
        Offset(left + tl, top),
        radius: Radius.circular(tl),
        clockwise: true,
      );
    } else {
      pTl.lineTo(left, top);
      pTl.lineTo(left + tl, top);
    }
    pTl.lineTo(left + len, top);
    drawCorner(pTl);

    // Coin haut-droit
    final pTr = Path()
      ..moveTo(right - len, top)
      ..lineTo(right - tr, top);
    if (tr > 0.5) {
      pTr.arcToPoint(
        Offset(right, top + tr),
        radius: Radius.circular(tr),
        clockwise: true,
      );
    } else {
      pTr.lineTo(right, top);
      pTr.lineTo(right, top + tr);
    }
    pTr.lineTo(right, top + len);
    drawCorner(pTr);

    // Coin bas-droit
    final pBr = Path()
      ..moveTo(right, bottom - len)
      ..lineTo(right, bottom - br);
    if (br > 0.5) {
      pBr.arcToPoint(
        Offset(right - br, bottom),
        radius: Radius.circular(br),
        clockwise: true,
      );
    } else {
      pBr.lineTo(right, bottom);
      pBr.lineTo(right - br, bottom);
    }
    pBr.lineTo(right - len, bottom);
    drawCorner(pBr);

    // Coin bas-gauche
    final pBl = Path()
      ..moveTo(left + len, bottom)
      ..lineTo(left + bl, bottom);
    if (bl > 0.5) {
      pBl.arcToPoint(
        Offset(left, bottom - bl),
        radius: Radius.circular(bl),
        clockwise: true,
      );
    } else {
      pBl.lineTo(left, bottom);
      pBl.lineTo(left, bottom - bl);
    }
    pBl.lineTo(left, bottom - len);
    drawCorner(pBl);
  }

  @override
  bool shouldRepaint(covariant _CornerAccentPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.glowColor != glowColor ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.progress != progress ||
        oldDelegate.borderRadius != borderRadius;
  }
}
