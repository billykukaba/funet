import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';

/// Tailles d'avatar FUNET (+ ~8–10 % vs anciennes valeurs).
abstract final class FunetAvatarSizes {
  static const double xs = 22; // stories rail
  static const double s = 36; // comments / chat bubble
  static const double m = 40; // publications / author
  static const double l = 48; // chat list / suggestions
  static const double xl = 56; // classement
  static const double profile = 92; // cover header mid
}

/// Avatar circulaire FUNET avec placeholder.
class FunetAvatar extends StatelessWidget {
  const FunetAvatar({
    super.key,
    this.imageUrl,
    this.size = FunetAvatarSizes.m,
    this.borderColor,
    this.borderWidth = 0,
    this.onTap,
  });

  final String? imageUrl;
  final double size;
  final Color? borderColor;
  final double borderWidth;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = size / 2;
    final hasUrl = imageUrl != null && imageUrl!.isNotEmpty;

    Widget avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: FunetColorRoles.neutralSurface,
        border: borderWidth > 0
            ? Border.all(
                color: borderColor ?? FunetColorRoles.neutralBorder,
                width: borderWidth,
              )
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: hasUrl
          ? Image.network(
              imageUrl!,
              fit: BoxFit.cover,
              width: size,
              height: size,
              errorBuilder: (_, __, ___) => _placeholder(radius),
            )
          : _placeholder(radius),
    );

    if (onTap != null) {
      avatar = GestureDetector(onTap: onTap, child: avatar);
    }
    return avatar;
  }

  Widget _placeholder(double radius) {
    return Center(
      child: FunetIcon(
        FunetSymbols.person,
        size: radius * 0.95,
        color: Colors.white.withOpacity(0.45),
        weight: 500,
      ),
    );
  }
}
