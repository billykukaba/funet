import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Icône Flow nav FUNET — deux calques vidéo + play.
///
/// Design de référence [VideoLayersOutlineIcon] :
/// carré arrière décalé, carré avant avec `play_arrow_rounded`.
class FunetFlowNavIcon extends StatelessWidget {
  const FunetFlowNavIcon({
    super.key,
    required this.size,
    this.color,
    this.selected = false,
  });

  final double size;
  final Color? color;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final resolved = color ??
        (selected
            ? FunetColorRoles.activeIndicator
            : FunetColorRoles.inactiveIconColor.withOpacity(0.72));

    // Masque le calque arrière (fond opaque sous le carré avant).
    final mask = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF0E0E10)
        : Colors.white;

    final stroke = size * 0.08;
    final layer = size * 0.78;
    final radius = size * 0.22;

    return Opacity(
      opacity: selected ? 1.0 : 0.92,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          children: [
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: layer,
                height: layer,
                decoration: BoxDecoration(
                  border: Border.all(color: resolved, width: stroke),
                  borderRadius: BorderRadius.circular(radius),
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              child: Container(
                width: layer,
                height: layer,
                decoration: BoxDecoration(
                  color: mask,
                  border: Border.all(color: resolved, width: stroke),
                  borderRadius: BorderRadius.circular(radius),
                ),
                child: Center(
                  child: Icon(
                    Icons.play_arrow_rounded,
                    size: size * 0.45,
                    color: resolved,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
