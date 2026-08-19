import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Press feedback discret (échelle / opacité) — premium, court, respect reduce-motion.
class FunetPressable extends StatefulWidget {
  const FunetPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.scale = FunetMotion.pressScale,
    this.pressedOpacity = 0.9,
    this.duration = FunetMotion.fast,
    this.borderRadius,
    this.behavior = HitTestBehavior.opaque,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool enabled;
  final double scale;
  final double pressedOpacity;
  final Duration duration;
  final BorderRadius? borderRadius;
  final HitTestBehavior behavior;

  @override
  State<FunetPressable> createState() => _FunetPressableState();
}

class _FunetPressableState extends State<FunetPressable> {
  bool _pressed = false;
  bool _hovered = false;

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    final duration = FunetMotion.duration(context, widget.duration);
    final curve = FunetMotion.curve(context);
    final targetScale = reduce
        ? 1.0
        : (_pressed
            ? widget.scale
            : (_hovered ? FunetMotion.hoverScale : 1.0));
    final targetOpacity =
        reduce ? 1.0 : (_pressed ? widget.pressedOpacity : 1.0);

    final content = AnimatedScale(
      scale: targetScale,
      duration: duration,
      curve: curve,
      child: AnimatedOpacity(
        opacity: targetOpacity,
        duration: duration,
        curve: curve,
        child: widget.child,
      ),
    );

    return MouseRegion(
      cursor: widget.enabled && widget.onTap != null
          ? SystemMouseCursors.click
          : MouseCursor.defer,
      onEnter: (_) {
        if (widget.enabled) setState(() => _hovered = true);
      },
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: widget.behavior,
        onTap: widget.enabled ? widget.onTap : null,
        onLongPress: widget.enabled ? widget.onLongPress : null,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        child: widget.borderRadius != null
            ? ClipRRect(borderRadius: widget.borderRadius!, child: content)
            : content,
      ),
    );
  }
}
