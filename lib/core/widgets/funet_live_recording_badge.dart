import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_brand_accents.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Indicateur « REC ● » — uniquement pendant le visionnage d’un Live.
///
/// Ne jamais afficher sur la carte Flow ; uniquement dans [LiveViewPage].
class FunetLiveRecordingBadge extends StatefulWidget {
  const FunetLiveRecordingBadge({super.key});

  @override
  State<FunetLiveRecordingBadge> createState() =>
      _FunetLiveRecordingBadgeState();
}

class _FunetLiveRecordingBadgeState extends State<FunetLiveRecordingBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (FunetMotion.reduce(context)) {
        _pulse.value = 1;
        return;
      }
      _pulse.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Enregistrement en direct',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.52),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.10)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'REC',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 11.5,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(width: 7),
            AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) {
                final t = Curves.easeInOut.transform(_pulse.value);
                final scale = 0.82 + 0.18 * t;
                final opacity = 0.72 + 0.28 * t;
                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: FunetBrandAccents.liveCorner.withOpacity(opacity),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: FunetBrandAccents.liveCornerGlow
                              .withOpacity(0.55 * opacity),
                          blurRadius: 6,
                          spreadRadius: 0.5,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
