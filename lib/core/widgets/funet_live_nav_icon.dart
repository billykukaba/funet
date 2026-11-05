import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// ===============================================================
/// FUNET — LIVE NAVIGATION ICON
/// ===============================================================
///
/// Icône Live personnalisée inspirée de la référence fournie.
///
/// Structure :
///
///       /\
///      /  \       ← antennes
///   ┌────────┐
///   │  LIVE  │
///   └────────┘
///
/// La géométrie est identique dans les deux états.
/// Seule la couleur change.
///
/// Inactif → blanc
/// Actif   → bleu FUNET
/// ===============================================================
class FunetLiveNavIcon extends StatelessWidget {
  const FunetLiveNavIcon({
    super.key,
    this.active = false,
    this.size = 27.0,
  });

  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = active ? FunetColors.primary : FunetColors.textPrimary;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FunetLiveIconPainter(
          color: color,
        ),
      ),
    );
  }
}

class _FunetLiveIconPainter extends CustomPainter {
  const _FunetLiveIconPainter({
    required this.color,
  });

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    // -------------------------------------------------------------
    // DIMENSIONS
    // -------------------------------------------------------------

    final bodyLeft = w * 0.10;
    final bodyRight = w * 0.90;
    final bodyTop = h * 0.30;
    final bodyBottom = h * 0.84;

    final bodyRadius = w * 0.17;

    // -------------------------------------------------------------
    // CORPS TV / LIVE
    // -------------------------------------------------------------

    final body = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        bodyLeft,
        bodyTop,
        bodyRight,
        bodyBottom,
      ),
      Radius.circular(bodyRadius),
    );

    canvas.drawRRect(body, stroke);

    // -------------------------------------------------------------
    // ANTENNE GAUCHE
    // -------------------------------------------------------------

    final leftAntenna = Path();

    leftAntenna.moveTo(
      w * 0.50,
      bodyTop,
    );

    leftAntenna.lineTo(
      w * 0.39,
      h * 0.12,
    );

    canvas.drawPath(
      leftAntenna,
      stroke,
    );

    // -------------------------------------------------------------
    // ANTENNE DROITE
    // -------------------------------------------------------------

    final rightAntenna = Path();

    rightAntenna.moveTo(
      w * 0.50,
      bodyTop,
    );

    rightAntenna.lineTo(
      w * 0.61,
      h * 0.12,
    );

    canvas.drawPath(
      rightAntenna,
      stroke,
    );

    // -------------------------------------------------------------
    // TEXTE LIVE
    // -------------------------------------------------------------
    //
    // Le texte est dessiné directement dans le canvas pour garder
    // une proportion constante avec l'icône.
    // -------------------------------------------------------------

    final textPainter = TextPainter(
      text: TextSpan(
        text: 'LIVE',
        style: TextStyle(
          color: color,
          fontSize: w * 0.25,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.35,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();

    final textX = (w - textPainter.width) / 2;

    final textY =
        bodyTop + ((bodyBottom - bodyTop) - textPainter.height) / 2;

    textPainter.paint(
      canvas,
      Offset(textX, textY),
    );
  }

  @override
  bool shouldRepaint(
    covariant _FunetLiveIconPainter oldDelegate,
  ) {
    return oldDelegate.color != color;
  }
}
