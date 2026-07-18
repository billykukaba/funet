import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Premium futuristic FUNET wordmark — Home header only.
class FunetHomeLogo extends StatefulWidget {
  const FunetHomeLogo({super.key});

  @override
  State<FunetHomeLogo> createState() => _FunetHomeLogoState();
}

class _FunetHomeLogoState extends State<FunetHomeLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _shimmer;
  late final Animation<double> _pulse;

  static const _letters = 'FUNET';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();
    _shimmer = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
    _pulse = Tween<double>(begin: 0.55, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 1, curve: Curves.easeInOut),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final glowStrength = _pulse.value;
        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            for (var i = 0; i < _letters.length; i++)
              _LogoLetter(
                letter: _letters[i],
                index: i,
                shimmer: _shimmer.value,
                glowStrength: glowStrength,
              ),
          ],
        );
      },
    );
  }
}

class _LogoLetter extends StatelessWidget {
  const _LogoLetter({
    required this.letter,
    required this.index,
    required this.shimmer,
    required this.glowStrength,
  });

  final String letter;
  final int index;
  final double shimmer;
  final double glowStrength;

  @override
  Widget build(BuildContext context) {
    final letterOffset = index / 4.0;
    final highlight = ((shimmer - letterOffset + 1) % 1.0);
    final shine = (1 - (highlight - 0.5).abs() * 2).clamp(0.0, 1.0);

    final baseColor = Color.lerp(
      FunetColors.cyan.withOpacity(0.88),
      Colors.white,
      shine * 0.85,
    )!;

    return Padding(
      padding: EdgeInsets.only(right: letter == 'T' ? 0 : 3.5),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Text(
            letter,
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w200,
              letterSpacing: 0,
              height: 1,
              foreground: Paint()
                ..style = PaintingStyle.fill
                ..color = FunetColors.cyan.withOpacity(0.35 * glowStrength)
                ..maskFilter =
                    MaskFilter.blur(BlurStyle.normal, 10 * glowStrength),
            ),
          ),
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  FunetColors.cyan.withOpacity(0.75 + shine * 0.2),
                  baseColor,
                  Color.lerp(FunetColors.cyan, const Color(0xFFB8F4FF), shine)!,
                ],
              ).createShader(bounds);
            },
            child: Text(
              letter,
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w300,
                letterSpacing: 0,
                height: 1,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
