import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';

/// Niveaux de badges créateurs — évolutif (pas uniquement bleu).
enum FunetCreatorBadgeTier {
  member,
  rising,
  verified,
  pro,
  elite,
  legend,
}

@immutable
class FunetCreatorBadgeStyle {
  const FunetCreatorBadgeStyle({
    required this.tier,
    required this.label,
    required this.color,
    this.filled = false,
  });

  final FunetCreatorBadgeTier tier;
  final String label;
  final Color color;
  final bool filled;
}

/// Catalogue de styles — le rendu UI peut évoluer sans changer les ids.
abstract final class FunetCreatorBadges {
  static FunetCreatorBadgeStyle styleFor(FunetCreatorBadgeTier tier) {
    return switch (tier) {
      FunetCreatorBadgeTier.member => const FunetCreatorBadgeStyle(
          tier: FunetCreatorBadgeTier.member,
          label: 'Membre',
          color: Color(0xFF8A93A3),
        ),
      FunetCreatorBadgeTier.rising => const FunetCreatorBadgeStyle(
          tier: FunetCreatorBadgeTier.rising,
          label: 'Rising',
          color: Color(0xFF3DDC97),
        ),
      FunetCreatorBadgeTier.verified => FunetCreatorBadgeStyle(
          tier: FunetCreatorBadgeTier.verified,
          label: 'Vérifié',
          color: FunetColorRoles.verifiedState,
          filled: true,
        ),
      FunetCreatorBadgeTier.pro => const FunetCreatorBadgeStyle(
          tier: FunetCreatorBadgeTier.pro,
          label: 'Pro',
          color: Color(0xFFD4A017),
          filled: true,
        ),
      FunetCreatorBadgeTier.elite => const FunetCreatorBadgeStyle(
          tier: FunetCreatorBadgeTier.elite,
          label: 'Elite',
          color: Color(0xFF9B6DFF),
          filled: true,
        ),
      FunetCreatorBadgeTier.legend => const FunetCreatorBadgeStyle(
          tier: FunetCreatorBadgeTier.legend,
          label: 'Legend',
          color: Color(0xFFE8C07A),
          filled: true,
        ),
    };
  }

  /// Résolution future depuis le profil / commerce — défaut member.
  static FunetCreatorBadgeTier resolveTier({
    bool premium = false,
    bool verified = false,
    int followers = 0,
  }) {
    if (followers >= 1000000) return FunetCreatorBadgeTier.legend;
    if (followers >= 250000) return FunetCreatorBadgeTier.elite;
    if (premium) return FunetCreatorBadgeTier.pro;
    if (verified) return FunetCreatorBadgeTier.verified;
    if (followers >= 10000) return FunetCreatorBadgeTier.rising;
    return FunetCreatorBadgeTier.member;
  }
}
