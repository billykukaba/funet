import 'package:flutter/material.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';

/// Corps Futexte pour le feed (sans SizedBox.expand).
class FuTextBody extends StatelessWidget {
  const FuTextBody({
    super.key,
    required this.text,
    required this.aesthetic,
    this.align = TextAlign.start,
  });

  final String text;
  final FuTextAesthetic aesthetic;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    return _FuTextStyled(text: text, aesthetic: aesthetic, align: align);
  }
}

/// FuText — text-only artistic publication body (carte immersive).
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
          child: _FuTextStyled(
            text: text,
            aesthetic: aesthetic,
            align: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _FuTextStyled extends StatelessWidget {
  const _FuTextStyled({
    required this.text,
    required this.aesthetic,
    required this.align,
  });

  final String text;
  final FuTextAesthetic aesthetic;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    switch (aesthetic) {
      case FuTextAesthetic.neonGlow:
        return ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [FunetColors.cyan, Color(0xFF7C5CFF), FunetColors.cyan],
          ).createShader(bounds),
          child: Text(
            text,
            textAlign: align,
            style: _baseStyle(
              fontSize: 20,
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
          textAlign: align,
          style: _baseStyle(
            fontSize: 18,
            fontWeight: FontWeight.w300,
            height: 1.45,
            fontStyle: FontStyle.italic,
            letterSpacing: 0.4,
          ),
        );

      case FuTextAesthetic.cyberMinimal:
        return Text(
          text.toUpperCase(),
          textAlign: align,
          style: _baseStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.0,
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
            textAlign: align,
            style: _baseStyle(
              fontSize: 19,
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
        const FunetIcon(FunetSymbols.autoAwesome,
            size: 14, color: FunetColorRoles.neutralIcon),
        const SizedBox(width: 4),
        Text(
          'FuText · ${_label(aesthetic)}',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: FunetColorRoles.secondaryText,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  static String labelOf(FuTextAesthetic a) => _label(a);

  static String _label(FuTextAesthetic a) {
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

/// Sélecteur de présentation Futexte (création).
class FuTextAestheticPicker extends StatelessWidget {
  const FuTextAestheticPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  /// `null` = présentation par défaut.
  final FuTextAesthetic? selected;
  final ValueChanged<FuTextAesthetic?> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = <(FuTextAesthetic?, String)>[
      (null, 'Défaut'),
      (FuTextAesthetic.neonGlow, 'Neon'),
      (FuTextAesthetic.elegantWave, 'Elegant'),
      (FuTextAesthetic.cyberMinimal, 'Cyber'),
      (FuTextAesthetic.softGradient, 'Gradient'),
    ];

    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final (value, label) = options[i];
          final active = selected == value;
          return GestureDetector(
            onTap: () => onChanged(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: active
                    ? FunetColors.favoriteGold.withOpacity(0.18)
                    : Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: active
                      ? FunetColors.favoriteGold.withOpacity(0.7)
                      : Colors.white.withOpacity(0.12),
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: active
                      ? FunetColors.favoriteGold
                      : Colors.white.withOpacity(0.78),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
