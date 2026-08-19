import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_pressable.dart';

/// Chip flottant « N nouvelles publications » — hors flux (aucun saut de layout).
class HomeNewPostsChip extends StatelessWidget {
  const HomeNewPostsChip({
    super.key,
    required this.count,
    required this.onTap,
    this.visible = true,
  });

  final int count;
  final VoidCallback onTap;
  final bool visible;

  String get _label {
    if (count <= 0) return '';
    if (count == 1) return '1 nouvelle publication';
    return '$count nouvelles publications';
  }

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    return IgnorePointer(
      ignoring: !visible || count <= 0,
      child: AnimatedOpacity(
        duration: reduce ? Duration.zero : FunetMotion.fast,
        opacity: visible && count > 0 ? 1 : 0,
        child: AnimatedScale(
          duration: reduce ? Duration.zero : FunetMotion.fast,
          scale: visible && count > 0 ? 1 : 0.96,
          curve: FunetMotion.enterCurve,
          child: FunetPressable(
            onTap: count > 0 ? onTap : null,
            scale: FunetMotion.microPressScale,
            borderRadius: BorderRadius.circular(24),
            child: Material(
              color: Colors.transparent,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xF0141820),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.12),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: FunetColorRoles.activeIndicator,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      AnimatedSwitcher(
                        duration: reduce ? Duration.zero : FunetMotion.fast,
                        switchInCurve: FunetMotion.enterCurve,
                        switchOutCurve: FunetMotion.exitCurve,
                        child: Text(
                          _label,
                          key: ValueKey(count),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
