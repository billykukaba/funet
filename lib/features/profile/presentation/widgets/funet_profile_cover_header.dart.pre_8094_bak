import 'package:flutter/material.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Couverture + avatar superposé + nom + @handle (Moi & profils publics).
class FunetProfileCoverHeader extends StatelessWidget {
  const FunetProfileCoverHeader({
    super.key,
    required this.user,
    this.bottom,
  });

  final UserProfile user;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 480;
    final isWide = width >= 800;
    final coverHeight = isNarrow ? 140.0 : (isWide ? 200.0 : 168.0);
    final avatarRadius = isNarrow ? 44.0 : (isWide ? 56.0 : 50.0);
    final maxContent = isWide ? 680.0 : double.infinity;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxContent),
        child: Padding(
          padding: EdgeInsets.fromLTRB(isNarrow ? 12 : 14, 4, isNarrow ? 12 : 14, 8),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  _CoverBanner(
                    height: coverHeight,
                    coverUrl: user.hasDistinctCover ? user.coverPhotoUrl : null,
                  ),
                  Positioned(
                    bottom: -(avatarRadius * 0.55),
                    child: _ProfileAvatar(
                      radius: avatarRadius,
                      photoUrl: user.profilePhotoUrl,
                    ),
                  ),
                ],
              ),
              SizedBox(height: avatarRadius * 0.7),
              Text(
                user.displayName,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                user.handle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: FunetColors.cyan.withOpacity(0.9),
                ),
              ),
              if (user.bio.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  user.bio,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.62),
                    height: 1.35,
                  ),
                ),
              ],
              if (bottom != null) ...[
                const SizedBox(height: 14),
                bottom!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CoverBanner extends StatelessWidget {
  const _CoverBanner({required this.height, this.coverUrl});

  final double height;
  final String? coverUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: coverUrl != null && coverUrl!.isNotEmpty
            ? Image.network(
                coverUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const _DefaultCover(),
              )
            : const _DefaultCover(),
      ),
    );
  }
}

class _DefaultCover extends StatelessWidget {
  const _DefaultCover();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF05060A),
            Color(0xFF0A1A2E),
            Color(0xFF00A3FF),
            Color(0xFF003D66),
            Color(0xFF000000),
          ],
          stops: [0.0, 0.35, 0.62, 0.82, 1.0],
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.radius, required this.photoUrl});

  final double radius;
  final String photoUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: FunetColors.black,
        border: Border.all(
          color: FunetColors.cyan.withOpacity(0.75),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.55),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: FunetColors.cyan.withOpacity(0.2),
            blurRadius: 18,
          ),
        ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: FunetColors.surface,
        backgroundImage: NetworkImage(photoUrl),
      ),
    );
  }
}
