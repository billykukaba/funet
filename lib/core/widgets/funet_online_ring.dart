import 'package:flutter/material.dart';
import 'package:funet/core/widgets/funet_profile_ring.dart';

/// Compatibilité — délègue au système officiel [FunetProfileRing].
///
/// Préférer [FunetProfileRing] / [FunetAvatar] pour les nouveaux usages.
class FunetOnlineRing extends StatelessWidget {
  const FunetOnlineRing({
    super.key,
    required this.size,
    required this.online,
    required this.child,
    this.strokeWidth,
    this.showAdd = false,
    this.hasStatus = false,
  });

  final double size;
  final bool online;
  final Widget child;

  /// Épaisseur de l'anneau. Défaut : proportionnel à [size].
  final double? strokeWidth;
  final bool showAdd;

  /// `true` → anneau Status premium ; `false` → anneau Profil.
  final bool hasStatus;

  @override
  Widget build(BuildContext context) {
    return FunetProfileRing(
      size: size,
      online: online,
      showAdd: showAdd,
      strokeWidth: strokeWidth,
      state: FunetProfileRing.resolveState(hasStatus: hasStatus),
      child: child,
    );
  }
}
