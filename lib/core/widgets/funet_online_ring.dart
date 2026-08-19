import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Anneau de présence premium — apparaît en fondu, respiration discrète.
class FunetOnlineRing extends StatefulWidget {
  const FunetOnlineRing({
    super.key,
    required this.size,
    required this.online,
    required this.child,
    this.strokeWidth = 2.2,
  });

  final double size;
  final bool online;
  final Widget child;
  final double strokeWidth;

  @override
  State<FunetOnlineRing> createState() => _FunetOnlineRingState();
}

class _FunetOnlineRingState extends State<FunetOnlineRing>
    with TickerProviderStateMixin {
  late final AnimationController _appear;
  late final AnimationController _breathe;
  late final Animation<double> _appearAnim;
  late final Animation<double> _breatheAnim;

  @override
  void initState() {
    super.initState();
    _appear = AnimationController(
      vsync: this,
      duration: FunetMotion.medium,
      value: widget.online ? 1 : 0,
    );
    _appearAnim = CurvedAnimation(parent: _appear, curve: FunetMotion.enterCurve);

    _breathe = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    _breatheAnim = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(parent: _breathe, curve: Curves.easeInOut),
    );

    if (widget.online) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !widget.online) return;
        if (FunetMotion.reduce(context)) return;
        _breathe.repeat(reverse: true);
      });
    }
  }

  @override
  void didUpdateWidget(covariant FunetOnlineRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.online == oldWidget.online) return;
    if (widget.online) {
      _appear.forward();
      if (!FunetMotion.reduce(context)) {
        _breathe.repeat(reverse: true);
      }
    } else {
      _appear.reverse();
      _breathe
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _appear.dispose();
    _breathe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);

    // Hors ligne : aucun trait / glow vert — avatar nu uniquement.
    if (!widget.online && _appear.value <= 0.01) {
      return SizedBox(
        width: widget.size,
        height: widget.size,
        child: ClipOval(child: widget.child),
      );
    }

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_appearAnim, _breatheAnim]),
        builder: (context, child) {
          final appear = reduce
              ? (widget.online ? 1.0 : 0.0)
              : _appearAnim.value;
          if (appear <= 0.01) {
            return ClipOval(child: child);
          }
          final breathe = reduce || !widget.online ? 1.0 : _breatheAnim.value;
          final ringOpacity = appear * (0.55 + 0.45 * breathe);
          final glowOpacity = appear * 0.18 * breathe;

          return Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: FunetColorRoles.onlineState
                    .withOpacity(ringOpacity.clamp(0.0, 1.0)),
                width: widget.strokeWidth,
              ),
              boxShadow: glowOpacity > 0.02
                  ? [
                      BoxShadow(
                        color: FunetColorRoles.onlineState
                            .withOpacity(glowOpacity.clamp(0.0, 1.0)),
                        blurRadius: 8,
                        spreadRadius: 0.2,
                      ),
                    ]
                  : null,
            ),
            child: Padding(
              padding: EdgeInsets.all(widget.strokeWidth * 0.35),
              child: ClipOval(child: child),
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}
