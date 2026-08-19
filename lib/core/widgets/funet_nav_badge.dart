import 'package:flutter/material.dart';
import 'package:funet/core/notifications/funet_activity_badge_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Pastille nav : nombre rouge (ex. « 2 », « 10 », « 99+ ») ou point important.
class FunetNavBadge extends StatelessWidget {
  const FunetNavBadge({super.key, required this.info});

  final FunetTabBadgeInfo info;

  @override
  Widget build(BuildContext context) {
    if (!info.visible) return const SizedBox.shrink();

    if (info.hasCount) {
      final wide = info.count > 9;
      return Container(
        constraints: BoxConstraints(
          minWidth: wide ? 18 : 15,
          minHeight: 15,
        ),
        padding: EdgeInsets.symmetric(horizontal: wide ? 4 : 3),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: FunetColorRoles.liveState,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: Colors.black.withOpacity(0.35),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.28),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          info.label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            height: 1.05,
            letterSpacing: -0.2,
          ),
        ),
      );
    }

    // Point rouge — événement important sans compteur.
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: FunetColorRoles.liveState,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.black.withOpacity(0.35),
          width: 1,
        ),
      ),
    );
  }
}
