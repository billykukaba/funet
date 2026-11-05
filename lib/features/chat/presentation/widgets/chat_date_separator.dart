import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Séparateur de date / « Nouveaux messages » pour la messagerie classique.
class FunetChatDateSeparator extends StatelessWidget {
  const FunetChatDateSeparator({super.key, required this.label});

  final String label;

  static String labelFor(DateTime at, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    final day = DateTime(at.year, at.month, at.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Aujourd’hui';
    if (diff == 1) return 'Hier';
    return '${at.day.toString().padLeft(2, '0')}/'
        '${at.month.toString().padLeft(2, '0')}/'
        '${at.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: FunetColorRoles.neutralSurface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
              color: FunetColorRoles.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class FunetScrollToBottomButton extends StatelessWidget {
  const FunetScrollToBottomButton({
    super.key,
    required this.onPressed,
    this.newCount = 0,
  });

  final VoidCallback onPressed;
  final int newCount;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2,
      color: FunetColorRoles.neutralSurfaceStrong,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: FunetColorRoles.activeIndicator,
              ),
              if (newCount > 0)
                Text(
                  '$newCount',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: FunetColorRoles.activeIndicator,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
