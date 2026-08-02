import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Micro messagerie classique — cercle blanc + onde vocale noire (pas un mic).
///
/// Distinct du Voice Pulse Jarvis (ne pas utiliser pour l’IA).
class FunetClassicMicButton extends StatefulWidget {
  const FunetClassicMicButton({
    super.key,
    required this.onPressed,
    this.enabled = true,
    this.size = 36,
  });

  final VoidCallback? onPressed;
  final bool enabled;
  final double size;

  @override
  State<FunetClassicMicButton> createState() => _FunetClassicMicButtonState();
}

class _FunetClassicMicButtonState extends State<FunetClassicMicButton> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final duration = FunetMotion.duration(
      context,
      const Duration(milliseconds: 150),
    );
    final waveSize = widget.size * 0.42;

    return Semantics(
      button: true,
      label: 'Message vocal',
      child: Tooltip(
        message: 'Message vocal',
        child: GestureDetector(
          onTapDown: widget.enabled && widget.onPressed != null
              ? (_) => setState(() => _pressed = true)
              : null,
          onTapUp: widget.enabled && widget.onPressed != null
              ? (_) {
                  setState(() => _pressed = false);
                  widget.onPressed?.call();
                }
              : null,
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 0.90 : 1,
            duration: duration,
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: widget.enabled ? 1 : 0.45,
              duration: duration,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.14),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: CustomPaint(
                  size: Size(waveSize, waveSize),
                  painter: const _VoiceWavePainter(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cinq barres verticales arrondies : petite — moyenne — grande — moyenne — petite.
class _VoiceWavePainter extends CustomPainter {
  const _VoiceWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF121212)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    // Hauteurs relatives (onde vocale centrée).
    const ratios = [0.38, 0.62, 1.0, 0.62, 0.38];
    final barW = size.width * 0.12;
    final gap = size.width * 0.08;
    final totalW = ratios.length * barW + (ratios.length - 1) * gap;
    var x = (size.width - totalW) / 2;
    final maxH = size.height * 0.92;
    final radius = Radius.circular(barW);

    for (final ratio in ratios) {
      final h = maxH * ratio;
      final top = (size.height - h) / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, top, barW, h),
          radius,
        ),
        paint,
      );
      x += barW + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
