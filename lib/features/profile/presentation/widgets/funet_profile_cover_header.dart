import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/navigation/funet_hero_tags.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_action_tile.dart';
import 'package:funet/core/widgets/funet_avatar.dart';
import 'package:funet/core/widgets/funet_premium_overlays.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

/// Couverture + avatar superposé + nom + @handle (Moi & profils publics).
class FunetProfileCoverHeader extends StatelessWidget {
  const FunetProfileCoverHeader({
    super.key,
    required this.user,
    this.bottom,
    this.avatarHeroTag,
  });

  final UserProfile user;
  final Widget? bottom;
  final Object? avatarHeroTag;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 480;
    final isWide = width >= 800;
    final coverHeight = isNarrow ? 140.0 : (isWide ? 200.0 : 168.0);
    final avatarRadius = isNarrow ? 44.0 : (isWide ? 56.0 : 50.0);
    final maxContent = isWide ? 680.0 : double.infinity;
    final isSelf =
        FunetCurrentUserStore.instance.isCurrentUserId(user.id);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxContent),
        child: Padding(
          padding:
              EdgeInsets.fromLTRB(isNarrow ? 12 : 14, 4, isNarrow ? 12 : 14, 8),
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
                      user: user,
                      editable: isSelf,
                      heroTag: avatarHeroTag,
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
                style: FunetTypography.titleLarge(),
              ),
              const SizedBox(height: 4),
              Text(
                user.handle,
                textAlign: TextAlign.center,
                style: FunetTypography.labelMedium(
                  color: FunetColorRoles.secondaryText,
                ),
              ),
              if (user.bio.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  user.bio,
                  textAlign: TextAlign.center,
                  style: FunetTypography.bodySmall(
                    color: FunetColorRoles.tertiaryText,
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
                cacheWidth: 1200,
                filterQuality: FilterQuality.medium,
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
            Color(0xFF0B1220),
            Color(0xFF152033),
            Color(0xFF000000),
          ],
          stops: [0.0, 0.35, 1.0],
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.radius,
    required this.user,
    required this.editable,
    this.heroTag,
  });

  final double radius;
  final UserProfile user;
  final bool editable;
  final Object? heroTag;

  Future<void> _editPhoto(BuildContext context) async {
    final store = FunetCurrentUserStore.instance;
    final choice = await showFunetBottomSheet<String>(
      context: context,
      builder: (ctx) {
        return FunetBottomSheetShell(
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const FunetSheetHeader(title: 'Photo de profil'),
                  FunetActionTile(
                    icon: FunetSymbols.image,
                    label: 'Changer la photo',
                    onTap: () => Navigator.pop(ctx, 'change'),
                  ),
                  if (store.hasProfilePicture)
                    FunetActionTile(
                      icon: FunetSymbols.delete,
                      label: 'Supprimer la photo',
                      destructive: true,
                      onTap: () => Navigator.pop(ctx, 'clear'),
                    ),
                  FunetActionTile(
                    icon: FunetSymbols.close,
                    label: 'Annuler',
                    onTap: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (choice == 'clear') {
      store.clearProfilePicture();
      return;
    }
    if (choice != 'change') return;

    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    final file = result?.files.single;
    final bytes = file?.bytes;
    if (bytes == null || bytes.isEmpty) return;
    store.setLocalAvatarBytes(bytes);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderColor =
        isDark ? Colors.white.withOpacity(0.28) : Colors.black.withOpacity(0.16);
    final size = radius * 2;
    final duration = FunetMotion.duration(
      context,
      const Duration(milliseconds: 220),
    );

    final avatar = Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: FunetColors.black,
        border: Border.all(color: borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.45),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FunetAvatar(
        userId: user.id,
        imageUrl: user.profilePhotoUrl,
        size: size,
        interactive: false,
        heroTag: heroTag ?? FunetHeroTags.avatar(user.id),
        semanticLabel: editable ? 'Photo de profil — modifier' : 'Photo de profil',
      ),
    );

    if (!editable) return avatar;

    return GestureDetector(
      onTap: () => _editPhoto(context),
      child: AnimatedScale(
        scale: 1,
        duration: duration,
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            avatar,
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: FunetColorRoles.surfaceElevated,
                border: Border.all(color: borderColor),
              ),
              child: FunetIcon(
                FunetSymbols.cameraAlt,
                size: 14,
                color: FunetColorRoles.iconSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
