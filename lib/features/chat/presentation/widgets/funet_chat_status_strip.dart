import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/funet_premium_profile_ring.dart';
import 'package:funet/core/widgets/funet_profile_ring.dart';

/// ===============================================================
/// FUNET — CHAT STATUS STRIP
/// ===============================================================
///
/// Système visuel officiel des Statuts dans Chat.
///
/// Anneau : [FunetProfileRing] (composant profil global FUNET).
///
/// IMPORTANT :
/// Ce composant est VISUEL.
/// Il ne possède aucune logique métier de statut.
/// Les données et callbacks viennent du système Chat existant.
/// ===============================================================

class FunetChatStatusStrip extends StatelessWidget {
  const FunetChatStatusStrip({
    super.key,
    required this.items,
    this.onStatusTap,
    this.onCreateStatus,
    this.avatarSize = 72.0,
    this.ringWidth = 3.0,
  });

  final List<FunetChatStatusItem> items;

  final ValueChanged<FunetChatStatusItem>? onStatusTap;

  final VoidCallback? onCreateStatus;

  /// Diamètre de la photo.
  final double avatarSize;

  /// Épaisseur de l'anneau.
  final double ringWidth;

  static const double _nameFontSize = 13;

  @override
  Widget build(BuildContext context) {
    final nameHeight = MediaQuery.textScalerOf(context).scale(_nameFontSize);
    final outer = avatarSize + 12;
    final height = math.max(116.0, outer + 7 + nameHeight + 12);

    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
        ),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(
          width: 16,
        ),
        itemBuilder: (context, index) {
          final item = items[index];

          return _FunetChatStatusItem(
            item: item,
            avatarSize: avatarSize,
            ringWidth: ringWidth,
            onTap: () => onStatusTap?.call(item),
            onCreateStatus: onCreateStatus,
          );
        },
      ),
    );
  }
}

/// ===============================================================
/// STATUS DATA
/// ===============================================================

class FunetChatStatusItem {
  const FunetChatStatusItem({
    required this.id,
    required this.name,
    required this.avatar,
    this.isYourStatus = false,
    this.isOnline = false,
    this.hasStatus = true,
    this.hasUnreadStatus = false,
  });

  final String id;

  final String name;

  final ImageProvider avatar;

  /// Premier élément = Votre statut.
  final bool isYourStatus;

  /// Vert uniquement si réellement en ligne.
  final bool isOnline;

  /// Indique si l'utilisateur possède actuellement un statut.
  final bool hasStatus;

  /// Permet au système existant de différencier lu/non-lu.
  final bool hasUnreadStatus;
}

/// ===============================================================
/// STATUS ITEM
/// ===============================================================

class _FunetChatStatusItem extends StatelessWidget {
  const _FunetChatStatusItem({
    required this.item,
    required this.avatarSize,
    required this.ringWidth,
    required this.onTap,
    required this.onCreateStatus,
  });

  final FunetChatStatusItem item;

  final double avatarSize;

  final double ringWidth;

  final VoidCallback? onTap;

  final VoidCallback? onCreateStatus;

  @override
  Widget build(BuildContext context) {
    final outer = avatarSize + 12;

    return Semantics(
      button: true,
      label: 'Statut ${item.name}',
      child: SizedBox(
        width: outer,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: item.isYourStatus ? onCreateStatus : onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FunetProfileRing(
                size: outer,
                strokeWidth: ringWidth,
                state: item.hasStatus
                    ? FunetProfileRingState.status
                    : FunetProfileRingState.none,
                online: !item.isYourStatus && item.isOnline,
                showAdd: item.isYourStatus,
                hasUnreadStatus: item.hasUnreadStatus,
                onAddTap: onCreateStatus,
                child: Image(
                  image: item.avatar,
                  fit: BoxFit.cover,
                  width: avatarSize,
                  height: avatarSize,
                  errorBuilder: (_, __, ___) => const ColoredBox(
                    color: FunetColorRoles.neutralSurface,
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 2,
                ),
                child: Text(
                  item.name,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: FunetColors.textPrimary,
                    fontSize: FunetChatStatusStrip._nameFontSize,
                    fontWeight: FontWeight.w400,
                    height: 1.0,
                    letterSpacing: -0.05,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compatibilité des tests de pixels. Le rendu est [FunetPremiumRingPainter].
class FunetStatusRingPainter extends CustomPainter {
  FunetStatusRingPainter({
    required this.strokeWidth,
    required this.hasStatus,
    required this.hasUnreadStatus,
  });

  final double strokeWidth;
  final bool hasStatus;
  final bool hasUnreadStatus;

  static const Color funetBlue = FunetPremiumRingPainter.funetBlue;

  @override
  void paint(Canvas canvas, Size size) {
    if (!hasStatus) return;
    const FunetPremiumRingPainter(
      progress: 0,
      animated: false,
      status: true,
    ).paint(canvas, size);
  }

  @override
  bool shouldRepaint(covariant FunetStatusRingPainter oldDelegate) {
    return oldDelegate.hasStatus != hasStatus ||
        oldDelegate.hasUnreadStatus != hasUnreadStatus ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
