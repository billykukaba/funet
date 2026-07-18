import 'package:flutter/material.dart';

/// Press feedback discret (échelle / opacité) — 120–180 ms.
class FunetPressable extends StatefulWidget {
  const FunetPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.scale = 0.97,
    this.pressedOpacity = 0.88,
    this.duration = const Duration(milliseconds: 140),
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

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final content = AnimatedScale(
      scale: _pressed ? widget.scale : 1,
      duration: widget.duration,
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: _pressed ? widget.pressedOpacity : 1,
        duration: widget.duration,
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );

    return GestureDetector(
      behavior: widget.behavior,
      onTap: widget.enabled ? widget.onTap : null,
      onLongPress: widget.enabled ? widget.onLongPress : null,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      child: widget.borderRadius != null
          ? ClipRRect(borderRadius: widget.borderRadius!, child: content)
          : content,
    );
  }
}
