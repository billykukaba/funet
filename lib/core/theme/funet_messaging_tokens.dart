import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Identité visuelle exclusive de la messagerie FUNET.
///
/// Signature : bulle translucide · avatar à cheval · coins organiques ·
/// fond de conversation toujours perceptible — jamais opaque WhatsApp/iMessage.
abstract final class FunetMessagingTokens {
  /// Rayon principal (coins éloignés de l’avatar).
  static const double bubbleRadius = 20;

  /// Coin empilé (messages groupés) — presque droit, style Telegram.
  static const double bubbleRadiusStacked = 5;

  /// Coin près de l’avatar — légère « queue » discrète.
  static const double bubbleRadiusNearAvatar = 8;

  /// Contour signature — fin, lumineux, jamais brut.
  static const Color bubbleOutline = Color(0x66FFFFFF);
  static const double bubbleOutlineWidth = 0.85;

  /// Remplissages translucides (le fond doit rester visible).
  static const Color sentFill = Color(0x5900A3FF);
  static const Color receivedFill = Color(0x4DFFFFFF);

  /// Typographie message — lecture luxueuse.
  static const double messageFontSize = 15.75;
  static const double messageLineHeight = 1.55;
  static const double messageLetterSpacing = 0.12;
  static const FontWeight messageWeight = FontWeight.w500;

  /// Marges internes.
  static const double bubblePadH = 14;
  static const double bubblePadBottom = 12;
  static const double bubblePadTop = 11;
  static const double bubblePadTopBare = 11;

  /// Espacement Telegram (même groupe) vs WhatsApp (groupes séparés).
  static const double messageGapTight = 2.5;
  static const double messageGapGroup = 15;

  /// Dock compositeur.
  static const double composerRadius = 26;
  static const double composerFieldRadius = 22;
  static const double composerActionSize = 42;
  static const Color composerDockFill = Color(0xE612161C);
  static const Color composerFieldFill = Color(0xF01A2028);

  static TextStyle messageStyle({required Color color}) => TextStyle(
        color: color,
        fontSize: messageFontSize,
        height: messageLineHeight,
        letterSpacing: messageLetterSpacing,
        fontWeight: FontWeight.w500,
        shadows: [
          Shadow(
            color: color.computeLuminance() > 0.55
                ? const Color(0x73000000)
                : const Color(0x99000000),
            blurRadius: 5,
            offset: const Offset(0, 0.6),
          ),
          Shadow(
            color: color.computeLuminance() > 0.55
                ? const Color(0x33000000)
                : const Color(0x66000000),
            blurRadius: 1.5,
            offset: Offset.zero,
          ),
        ],
      );

  static List<BoxShadow> get bubbleShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.10),
          blurRadius: 12,
          spreadRadius: -4,
          offset: const Offset(0, 4),
        ),
        BoxShadow(
          color: FunetColors.funetBlue.withOpacity(0.05),
          blurRadius: 6,
          offset: const Offset(0, 1),
        ),
      ];

  static List<BoxShadow> get composerShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.28),
          blurRadius: 24,
          spreadRadius: -4,
          offset: const Offset(0, -4),
        ),
        BoxShadow(
          color: FunetColorRoles.activeIndicator.withOpacity(0.08),
          blurRadius: 16,
          offset: const Offset(0, -2),
        ),
      ];
}
