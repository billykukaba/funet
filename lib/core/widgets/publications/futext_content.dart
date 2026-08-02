import 'package:flutter/material.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';

/// FuText — text-only artistic publication body.
class FuTextContent extends StatelessWidget {
  const FuTextContent({
    super.key,
    required this.text,
    required this.aesthetic,
  });

  final String text;
  final FuTextAesthetic aesthetic;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          child: _buildStyledText(),
        ),
      ),
    );
  }

  Widget _buildStyledText() {
    switch (aesthetic) {
      case FuTextAesthetic.neonGlow:
        return ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [FunetColors.cyan, Color(0xFF7C5CFF), FunetColors.cyan],
          ).createShader(bounds),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: _baseStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              shadows: [
                Shadow(
                  color: FunetColors.cyan.withOpacity(0.65),
                  blurRadius: 18,
                ),
              ],
            ).copyWith(color: Colors.white),
          ),
        );

      case FuTextAesthetic.elegantWave:
        return Text(
          text,
          textAlign: TextAlign.center,
          style: _baseStyle(
            fontSize: 20,
            fontWeight: FontWeight.w300,
            height: 1.45,
            fontStyle: FontStyle.italic,
            letterSpacing: 0.4,
          ),
        );

      case FuTextAesthetic.cyberMinimal:
        return Text(
          text.toUpperCase(),
          textAlign: TextAlign.center,
          style: _baseStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.2,
          ),
        );

      case FuTextAesthetic.softGradient:
        return ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white.withOpacity(0.95),
              FunetColors.cyan.withOpacity(0.85),
            ],
          ).createShader(bounds),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: _baseStyle(
              fontSize: 21,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ).copyWith(color: Colors.white),
          ),
        );
    }
  }

  TextStyle _baseStyle({
    required double fontSize,
    FontWeight? fontWeight,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
    List<Shadow>? shadows,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      fontStyle: fontStyle,
      color: Colors.white.withOpacity(0.94),
      shadows: shadows,
    );
  }
}

/// Small label showing FuText type + aesthetic name.
class FuTextTypeBadge extends StatelessWidget {
  const FuTextTypeBadge({super.key, required this.aesthetic});

  final FuTextAesthetic aesthetic;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FunetIcon(FunetSymbols.autoAwesome,
            size: 14, color: FunetColorRoles.neutralIcon),
        const SizedBox(width: 4),
        Text(
          'FuText · ${_label(aesthetic)}',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: FunetColorRoles.secondaryText,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  String _label(FuTextAesthetic a) {
    switch (a) {
      case FuTextAesthetic.neonGlow:
        return 'Neon';
      case FuTextAesthetic.elegantWave:
        return 'Elegant';
      case FuTextAesthetic.cyberMinimal:
        return 'Cyber';
      case FuTextAesthetic.softGradient:
        return 'Gradient';
    }
  }
}
