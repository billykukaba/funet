import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Official FUNET messaging glyph — rounded outline bubble (X DM style).
class FunetXMessageGlyph extends StatelessWidget {
  const FunetXMessageGlyph({
    super.key,
    this.size = 22,
    this.color,
    this.strokeWidth,
  });

  final double size;
  final Color? color;
  final double? strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _FunetXMessagePainter(
        color: color ?? FunetColors.cyan,
        strokeWidth: strokeWidth ?? size * 0.075,
      ),
    );
  }
}

class _FunetXMessagePainter extends CustomPainter {
  _FunetXMessagePainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final bubbleRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.1, h * 0.14, w * 0.8, h * 0.58),
      Radius.circular(w * 0.22),
    );
    canvas.drawRRect(bubbleRect, stroke);

    final tail = Path()
      ..moveTo(w * 0.24, h * 0.72)
      ..quadraticBezierTo(w * 0.16, h * 0.86, w * 0.2, h * 0.9)
      ..quadraticBezierTo(w * 0.28, h * 0.8, w * 0.36, h * 0.72);
    canvas.drawPath(tail, stroke);
  }

  @override
  bool shouldRepaint(covariant _FunetXMessagePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Bottom navigation Chat tab.
class FunetXMessageNavIcon extends StatelessWidget {
  const FunetXMessageNavIcon({super.key, this.selected = false});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return FunetXMessageGlyph(
      size: selected ? 26 : 24,
      color: selected ? FunetColors.cyan : Colors.white.withOpacity(0.82),
    );
  }
}

/// Glass circular shell + message glyph — Home DM, Chat shortcuts.
class FunetXMessageButton extends StatefulWidget {
  const FunetXMessageButton({
    super.key,
    this.onTap,
    this.size = 20,
    this.diameter = 40,
    this.tooltip,
    this.selected = false,
  });

  final VoidCallback? onTap;
  final double size;
  final double diameter;
  final String? tooltip;
  final bool selected;

  @override
  State<FunetXMessageButton> createState() => _FunetXMessageButtonState();
}

class _FunetXMessageButtonState extends State<FunetXMessageButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.selected || _hovered;
    final scale = _pressed ? 0.92 : (_hovered ? 1.06 : 1.0);

    Widget icon = AnimatedScale(
      scale: scale,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: widget.diameter,
            height: widget.diameter,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(active ? 0.08 : 0.05),
            ),
            child: FunetXMessageGlyph(
              size: widget.size,
              color: widget.selected || active
                  ? FunetColors.cyan
                  : FunetColors.cyan.withOpacity(0.95),
            ),
          ),
        ),
      ),
    );

    if (widget.onTap != null) {
      icon = MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: Tooltip(
            message: widget.tooltip ?? 'Messages',
            child: icon,
          ),
        ),
      );
    }

    return icon;
  }
}
