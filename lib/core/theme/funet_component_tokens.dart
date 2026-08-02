import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_spacing.dart';

/// Tokens de composants — tailles tactiles, hauteurs, densités.
abstract final class FunetComponentTokens {
  /// Zone tactile minimale recommandée.
  static const double minTouchTarget = 44;
  static const double minTouchTargetComfort = 48;

  static const double iconSmall = 16;
  static const double iconMedium = 20;
  static const double iconLarge = 24;
  static const double iconNavigation = 24;
  static const double iconHero = 40;

  static const double buttonHeight = 48;
  static const double buttonHeightCompact = 40;
  static const double inputHeight = 48;
  static const double navBarHeight = 72;
  static const double appBarHeight = 56;

  static const double avatarXs = 22;
  static const double avatarS = 36;
  static const double avatarM = 40;
  static const double avatarL = 48;
  static const double avatarXl = 56;

  static EdgeInsets get listTilePadding => const EdgeInsets.symmetric(
        horizontal: FunetSpacing.l,
        vertical: FunetSpacing.m,
      );

  static BorderRadius get sheetRadius => const BorderRadius.vertical(
        top: Radius.circular(FunetRadius.xl),
      );

  static Duration pressDuration(BuildContext context) =>
      FunetMotion.duration(context, FunetMotion.fast);

  static Color get sheetHandle => FunetColorRoles.neutralBorder;
}
