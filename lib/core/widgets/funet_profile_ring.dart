import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/funet_premium_profile_ring.dart';

/// État visuel de l'anneau de profil FUNET officiel.
///
/// La présence [online] et le badge « + » restent orthogonaux
/// (passés séparément sur [FunetProfileRing]).
enum FunetProfileRingState {
  /// Aucun anneau (ex. statut expiré dans la rangée Chat).
  none,

  /// Profil FUNET sans statut — même géométrie, rendu profil.
  profile,

  /// Statut actif — dégradé premium cyan → bleu → violet.
  status,
}

/// ===============================================================
/// FUNET — PROFILE RING (système officiel)
/// ===============================================================
///
/// Anneau unique pour tous les profils / avatars FUNET :
/// Chat · Home · Flow · Découvrir · Fusion · Moi · Status.
///
/// Référence visuelle : FunetChatStatusStrip (FUNET STATUS).
///
/// Visuel uniquement — aucune logique métier.
/// ===============================================================
class FunetProfileRing extends StatelessWidget {
  const FunetProfileRing({
    super.key,
    required this.size,
    required this.child,
    this.state = FunetProfileRingState.profile,
    this.online = false,
    this.showAdd = false,
    this.hasUnreadStatus = false,
    this.strokeWidth,
    this.onAddTap,
  });

  /// Diamètre extérieur (anneau inclus).
  final double size;

  final Widget child;

  final FunetProfileRingState state;

  /// Pastille verte — uniquement si réellement en ligne.
  final bool online;

  /// Badge « + » (Votre statut). Remplace la pastille verte.
  final bool showAdd;

  /// Lueur premium pour un statut non lu.
  final bool hasUnreadStatus;

  /// Épaisseur de l'anneau. Défaut : proportionnel à [size].
  final double? strokeWidth;

  final VoidCallback? onAddTap;

  /// Résout l'état à partir des flags historiques [hasStatus].
  static FunetProfileRingState resolveState({
    required bool hasStatus,
    bool allowNone = false,
  }) {
    if (hasStatus) return FunetProfileRingState.status;
    if (allowNone) return FunetProfileRingState.none;
    return FunetProfileRingState.profile;
  }

  @override
  Widget build(BuildContext context) {
    final stroke = (strokeWidth ?? size * 0.042).clamp(2.0, size * 0.08);
    final gap = (size * 0.035).clamp(2.5, 4.5);
    final onlineDot = (size * 0.22).clamp(8.0, 18.0);
    final plusSize = (size * 0.36).clamp(18.0, 29.0);

    final showRing = state != FunetProfileRingState.none;
    final activeStatus = state == FunetProfileRingState.status;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (showRing)
            FunetPremiumProfileRing(
              size: size,
              animated: activeStatus,
              status: activeStatus,
              inset: stroke + gap,
              child: child,
            )
          else
            Padding(
              padding: EdgeInsets.all(stroke + gap),
              child: ClipOval(child: child),
            ),
          if (showAdd)
            Positioned(
              right: -1,
              bottom: 0,
              child: _FunetProfilePlusButton(
                size: plusSize,
                onTap: onAddTap,
              ),
            )
          else if (online)
            Positioned(
              right: 0,
              bottom: size * 0.02,
              child: _FunetProfileOnlineDot(size: onlineDot),
            ),
        ],
      ),
    );
  }
}


class _FunetProfilePlusButton extends StatelessWidget {
  const _FunetProfilePlusButton({
    required this.size,
    required this.onTap,
  });

  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('funet-status-plus'),
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: FunetColors.primary,
          shape: BoxShape.circle,
          border: Border.all(
            color: FunetColors.background,
            width: (size * 0.07).clamp(1.5, 2.0),
          ),
          boxShadow: const [
            BoxShadow(
              color: FunetColors.primarySoft,
              blurRadius: 7,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Center(
          child: Icon(
            Icons.add_rounded,
            size: size * 0.69,
            color: FunetColors.white,
          ),
        ),
      ),
    );
  }
}

class _FunetProfileOnlineDot extends StatelessWidget {
  const _FunetProfileOnlineDot({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('funet-status-online'),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: FunetColorRoles.onlineState,
        shape: BoxShape.circle,
        border: Border.all(
          color: FunetColors.background,
          width: (size * 0.11).clamp(1.5, 2.0),
        ),
        boxShadow: [
          BoxShadow(
            color: FunetColorRoles.onlineState.withValues(alpha: 0.4),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }
}
