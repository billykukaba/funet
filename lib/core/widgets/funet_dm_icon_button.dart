import 'package:flutter/material.dart';
import 'package:funet/core/widgets/funet_send_button.dart';

class FunetDmIconButton extends StatefulWidget {
  const FunetDmIconButton({
    super.key,
    this.onTap,
    this.size = 20,
    this.padding = const EdgeInsets.all(8),
    this.tooltip,
  });

  final VoidCallback? onTap;
  final double size;
  final EdgeInsetsGeometry padding;
  final String? tooltip;

  @override
  State<FunetDmIconButton> createState() => _FunetDmIconButtonState();
}

class _FunetDmIconButtonState extends State<FunetDmIconButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.secondary;
    final scale = _pressed ? 0.92 : (_hovered ? 1.06 : 1.0);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: Tooltip(
          message: widget.tooltip ?? 'Direct message',
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 140),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: widget.padding,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(_hovered ? 0.12 : 0.07),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
                boxShadow: [
                  BoxShadow(
                    color: accent.withOpacity(_hovered ? 0.25 : 0.12),
                    blurRadius: _hovered ? 18 : 10,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: FunetSendIcon(
                size: widget.size,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
