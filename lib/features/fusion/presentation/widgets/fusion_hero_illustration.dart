import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Illustration de présentation Fusion — smartphone + call multi-participants.
class FusionHeroIllustration extends StatelessWidget {
  const FusionHeroIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxH =
            constraints.maxHeight.isFinite ? constraints.maxHeight : 420.0;
        final maxW = constraints.maxWidth;
        return Center(
          child: CustomPaint(
            size: Size(
              math.min(maxW, 420),
              math.min(maxH, 480),
            ),
            painter: _FusionPhonePainter(),
          ),
        );
      },
    );
  }
}

class _FusionPhonePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final phoneW = size.width * 0.46;
    final phoneH = size.height * 0.88;
    final left = cx - phoneW / 2;
    final top = size.height * 0.06;
    final radius = phoneW * 0.14;
    final phoneRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, phoneW, phoneH),
      Radius.circular(radius),
    );

    // Soft blue glow behind the phone.
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          FunetColors.logoBlue.withOpacity(0.28),
          FunetColors.logoBlue.withOpacity(0.06),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(cx, top + phoneH * 0.45),
          radius: phoneW * 1.35,
        ),
      );
    canvas.drawCircle(Offset(cx, top + phoneH * 0.45), phoneW * 1.35, glow);

    // Device body.
    final body = Paint()
      ..color = const Color(0xFF0B0D12)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(phoneRect, body);

    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = FunetColors.logoBlue.withOpacity(0.55);
    canvas.drawRRect(phoneRect, edge);

    // Screen inset.
    final inset = phoneW * 0.06;
    final screen = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        left + inset,
        top + inset * 1.6,
        phoneW - inset * 2,
        phoneH - inset * 3.2,
      ),
      Radius.circular(radius * 0.72),
    );
    canvas.drawRRect(
      screen,
      Paint()..color = const Color(0xFF05070C),
    );

    final screenBounds = screen.outerRect;
    canvas.save();
    canvas.clipRRect(screen);

    // Status / Fusion header.
    final headerPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          FunetColors.logoBlue.withOpacity(0.35),
          Colors.transparent,
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(
        Rect.fromLTWH(
          screenBounds.left,
          screenBounds.top,
          screenBounds.width,
          screenBounds.height * 0.18,
        ),
      );
    canvas.drawRect(
      Rect.fromLTWH(
        screenBounds.left,
        screenBounds.top,
        screenBounds.width,
        screenBounds.height * 0.16,
      ),
      headerPaint,
    );

    _drawLabel(
      canvas,
      'FUNET Fusion',
      Offset(screenBounds.center.dx,
          screenBounds.top + screenBounds.height * 0.07),
      fontSize: phoneW * 0.065,
      color: Colors.white.withOpacity(0.92),
      weight: FontWeight.w700,
    );

    // Participant grid on screen (2x3).
    const cols = 2;
    const rows = 3;
    final gridPad = screenBounds.width * 0.06;
    final gridTop = screenBounds.top + screenBounds.height * 0.15;
    final gridBottom = screenBounds.bottom - screenBounds.height * 0.16;
    final gridLeft = screenBounds.left + gridPad;
    final gridRight = screenBounds.right - gridPad;
    final gap = screenBounds.width * 0.035;
    final cellW = (gridRight - gridLeft - gap * (cols - 1)) / cols;
    final cellH = (gridBottom - gridTop - gap * (rows - 1)) / rows;

    final tiles = [
      (label: 'Vous', host: true, tone: 0.22),
      (label: 'Aiko', host: false, tone: 0.16),
      (label: 'Luca', host: false, tone: 0.18),
      (label: 'Mila', host: false, tone: 0.14),
      (label: 'Sky', host: false, tone: 0.17),
      (label: 'Nova', host: false, tone: 0.15),
    ];

    for (var i = 0; i < tiles.length; i++) {
      final c = i % cols;
      final r = i ~/ cols;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          gridLeft + c * (cellW + gap),
          gridTop + r * (cellH + gap),
          cellW,
          cellH,
        ),
        Radius.circular(cellW * 0.16),
      );
      final tile = tiles[i];
      canvas.drawRRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(
                const Color(0xFF10141C),
                FunetColors.logoBlue,
                tile.tone,
              )!,
              const Color(0xFF07090E),
            ],
          ).createShader(rect.outerRect),
      );

      if (tile.host) {
        canvas.drawRRect(
          rect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = FunetColors.logoBlue.withOpacity(0.9),
        );
      } else {
        canvas.drawRRect(
          rect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = Colors.white.withOpacity(0.12),
        );
      }

      // Avatar circle.
      final avatarR = math.min(cellW, cellH) * 0.22;
      final avatarC = Offset(rect.center.dx, rect.center.dy - cellH * 0.08);
      canvas.drawCircle(
        avatarC,
        avatarR,
        Paint()
          ..color = FunetColors.logoBlue.withOpacity(tile.host ? 0.55 : 0.28),
      );
      canvas.drawCircle(
        avatarC,
        avatarR,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Colors.white.withOpacity(0.35),
      );

      _drawLabel(
        canvas,
        tile.label,
        Offset(rect.center.dx, rect.bottom - cellH * 0.18),
        fontSize: phoneW * 0.045,
        color:
            tile.host ? FunetColors.logoBlue : Colors.white.withOpacity(0.85),
        weight: FontWeight.w600,
      );
    }

    // Bottom call controls strip.
    final ctrlY = screenBounds.bottom - screenBounds.height * 0.08;
    final ctrlR = phoneW * 0.055;
    final centers = [
      screenBounds.center.dx - phoneW * 0.16,
      screenBounds.center.dx,
      screenBounds.center.dx + phoneW * 0.16,
    ];
    final ctrlColors = [
      Colors.white.withOpacity(0.16),
      const Color(0xFFFF3B30),
      Colors.white.withOpacity(0.16),
    ];
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(centers[i], ctrlY),
        ctrlR,
        Paint()..color = ctrlColors[i],
      );
    }

    canvas.restore();

    // Notch.
    final notchW = phoneW * 0.28;
    final notchH = phoneW * 0.045;
    final notch = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, top + inset * 0.95),
        width: notchW,
        height: notchH,
      ),
      Radius.circular(notchH),
    );
    canvas.drawRRect(notch, Paint()..color = const Color(0xFF05060A));
  }

  void _drawLabel(
    Canvas canvas,
    String text,
    Offset center, {
    required double fontSize,
    required Color color,
    FontWeight weight = FontWeight.w500,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: weight,
          letterSpacing: 0.2,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
