import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';

/// Flow Live sub-feature — camera outline + red live dot.
class FlowLiveIcon extends StatelessWidget {
  const FlowLiveIcon({
    super.key,
    this.size = 22,
    this.selected = false,
  });

  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? FunetColorRoles.activeIndicator
        : FunetColorRoles.inactiveIndicator;

    return SizedBox(
      width: size + 6,
      height: size + 6,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          FunetIcon(
            FunetSymbols.videocam,
            size: size,
            color: color,
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              width: size * 0.28,
              height: size * 0.28,
              decoration: BoxDecoration(
                color: const Color(0xFFFF3B30),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF3B30).withOpacity(0.65),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
