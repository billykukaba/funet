import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Enveloppe d’icône « vivante » — respiration + bounce au tap / sélection.
///
/// À utiliser autour de [FunetIcon], glyphs Chat, etc.
class FunetLivingIcon extends StatefulWidget {
  const FunetLivingIcon({
    super.key,
    required this.child,
    this.selected = false,
    this.enableBreath = true,
    this.onTap,
  });

  final Widget child;
  final bool selected;
  final bool enableBreath;
  final VoidCallback? onTap;

  @override
  State<FunetLivingIcon> createState() => _FunetLivingIconState();
}

class _FunetLivingIconState extends State<FunetLivingIcon>
    with TickerProviderStateMixin {
  late final AnimationController _breath;
  late final AnimationController _pop;
  var _pressed = false;

  @override
  void initState() {
    super.initState();
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _pop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
  }

  @override
  void didUpdateWidget(covariant FunetLivingIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected ||
        oldWidget.enableBreath != widget.enableBreath) {
      _syncBreath();
      if (widget.selected && !oldWidget.selected) {
        _pop.forward(from: 0);
      }
    }
  }

  void _syncBreath() {
    if (!mounted) return;
    final reduce = FunetMotion.reduce(context);
    if (reduce || !widget.enableBreath || !widget.selected) {
      _breath.stop();
      _breath.value = 0.5;
      return;
    }
    if (!_breath.isAnimating) _breath.repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBreath();
  }

  @override
  void dispose() {
    _breath.dispose();
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    final press = _pressed ? 0.92 : 1.0;

    Widget icon = AnimatedBuilder(
      animation: Listenable.merge([_breath, _pop]),
      builder: (context, child) {
        final breath = reduce || !widget.selected
            ? 1.0
            : 1.0 + ((_breath.value - 0.5) * 0.05);
        final popT = Curves.easeOutBack.transform(_pop.value.clamp(0.0, 1.0));
        final popScale = 1.0 + (1 - popT) * 0.12;
        return Transform.scale(
          scale: breath * press * popScale,
          child: child,
        );
      },
      child: widget.child,
    );

    if (widget.onTap == null) return icon;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: icon,
    );
  }
}
