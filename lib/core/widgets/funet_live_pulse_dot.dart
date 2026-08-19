import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Pastille Live — respiration douce (pas de clignotement agressif).
class FunetLivePulseDot extends StatefulWidget {
  const FunetLivePulseDot({
    super.key,
    this.size = 6,
    this.color = FunetColorRoles.liveState,
    this.showHalo = true,
  });

  final double size;
  final Color color;
  final bool showHalo;

  @override
  State<FunetLivePulseDot> createState() => _FunetLivePulseDotState();
}

class _FunetLivePulseDotState extends State<FunetLivePulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  var _started = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: FunetMotion.pulse,
      value: 1,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (FunetMotion.reduce(context)) {
      _c.value = 1;
    } else {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = reduce ? 1.0 : _c.value;
        final opacity = 0.55 + (0.45 * t);
        final halo = 0.2 + (0.35 * t);
        return SizedBox(
          width: widget.size * 2.2,
          height: widget.size * 2.2,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (widget.showHalo && !reduce)
                Container(
                  width: widget.size * (1.6 + 0.4 * t),
                  height: widget.size * (1.6 + 0.4 * t),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.color.withOpacity(halo * 0.35),
                  ),
                ),
              Opacity(
                opacity: opacity,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    color: widget.color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: widget.color.withOpacity(0.45),
                        blurRadius: 4 + (2 * t),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
