import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_avatar.dart';

/// Icône « Moi » de la barre principale — photo live + bordure fine.
class FunetNavMeAvatar extends StatelessWidget {
  const FunetNavMeAvatar({
    super.key,
    required this.size,
    required this.selected,
  });

  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final duration = FunetMotion.duration(
      context,
      const Duration(milliseconds: 220),
    );
    final store = FunetCurrentUserStore.instance;

    // Bordure extrêmement fine, adaptée clair / sombre.
    final borderColor = isDark
        ? Colors.white.withOpacity(selected ? 0.42 : 0.22)
        : Colors.black.withOpacity(selected ? 0.28 : 0.14);

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final hasPhoto = store.hasProfilePicture;
        return AnimatedContainer(
          duration: duration,
          curve: FunetMotion.curve(context),
          width: size + 2,
          height: size + 2,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: FunetColorRoles.activeIndicator.withOpacity(0.28),
                      blurRadius: 6,
                      spreadRadius: 0.2,
                    ),
                  ]
                : null,
          ),
          child: hasPhoto
              ? FunetAvatar(
                  userId: store.user.id,
                  imageUrl: store.profilePictureUrl,
                  size: size,
                  borderWidth: 0.9,
                  borderColor: borderColor,
                  interactive: false,
                  semanticLabel: 'Moi — photo de profil',
                )
              : _DefaultMeIcon(size: size, selected: selected),
        );
      },
    );
  }
}

class _DefaultMeIcon extends StatelessWidget {
  const _DefaultMeIcon({required this.size, required this.selected});

  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? FunetColorRoles.activeIndicator
        : FunetColorRoles.inactiveIconColor;
    return FunetIcon(
      FunetSymbols.me,
      filled: selected,
      selected: selected,
      weight: selected ? 600 : 500,
      size: size,
      color: color,
    );
  }
}
