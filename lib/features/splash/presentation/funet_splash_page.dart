import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:funet/core/branding/funet_brand_assets.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Premium ~3 s opening sequence for FUNET.
class FunetSplashPage extends StatefulWidget {
  const FunetSplashPage({super.key, required this.onFinished});

  final VoidCallback onFinished;

  static const totalDuration = Duration(milliseconds: 3000);

  @override
  State<FunetSplashPage> createState() => _FunetSplashPageState();
}

class _FunetSplashPageState extends State<FunetSplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _glowStrength;
  late final Animation<double> _pulseScale;
  late final Animation<double> _rippleProgress;
  late final Animation<double> _lightBurst;
  late final Animation<double> _backgroundLift;
  late final Animation<double> _exitFade;
  late final Animation<double> _novaOpacity;

  static const _logoSize = 168.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: FunetSplashPage.totalDuration,
    );

    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.22, curve: Curves.easeOut),
    );

    _glowStrength = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 0.42, curve: Curves.easeInOutCubic),
    );

    _pulseScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.045)
            .chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.045, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 50,
      ),
    ]).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.38, 0.62, curve: Curves.linear),
      ),
    );

    _logoScale = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.38, 0.62, curve: Curves.easeInOutCubic),
    );

    _rippleProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.34, 0.58, curve: Curves.easeOutCubic),
    );

    _lightBurst = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.58, 0.82, curve: Curves.easeInOutCubic),
    );

    _backgroundLift = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.72, 0.96, curve: Curves.easeInOutCubic),
    );

    _exitFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.88, 1.0, curve: Curves.easeIn),
    );

    _novaOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.88, curve: Curves.easeOut),
      reverseCurve: Curves.easeIn,
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onFinished();
      }
    });

    SchedulerBinding.instance.scheduleFrameCallback((_) {
      if (!mounted) return;
      _controller.forward();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(
      const AssetImage(FunetBrandAssets.officialLogo),
      context,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final bgColor = Color.lerp(
            FunetColors.black,
            FunetColors.white,
            _backgroundLift.value,
          )!;

          return ColoredBox(
            color: bgColor,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_lightBurst.value > 0)
                  _LightBurstOverlay(strength: _lightBurst.value),
                Center(
                  child: Opacity(
                    opacity: (1 - _exitFade.value).clamp(0.0, 1.0),
                    child: Transform.scale(
                      scale: _pulseScale.value * (0.96 + _logoScale.value * 0.04),
                      child: Opacity(
                        opacity: _logoOpacity.value,
                        child: SizedBox(
                          width: _logoSize * 1.55,
                          height: _logoSize * 1.55,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              if (_rippleProgress.value > 0)
                                CustomPaint(
                                  size: Size.square(_logoSize * 1.55),
                                  painter: _RipplePainter(
                                    progress: _rippleProgress.value,
                                    color: FunetColors.logoBlue,
                                  ),
                                ),
                              if (_glowStrength.value > 0)
                                CustomPaint(
                                  size: Size.square(_logoSize * 1.35),
                                  painter: _GlowRingPainter(
                                    strength: _glowStrength.value,
                                    color: FunetColors.logoBlue,
                                  ),
                                ),
                              Image.asset(
                                FunetBrandAssets.officialLogo,
                                width: _logoSize,
                                height: _logoSize,
                                fit: BoxFit.contain,
                                filterQuality: FilterQuality.high,
                                gaplessPlayback: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 28,
                  child: Opacity(
                    opacity: (_novaOpacity.value *
                            (1 - _backgroundLift.value * 1.25))
                        .clamp(0.0, 1.0),
                    child: _NovaTechFooter(onDark: _backgroundLift.value < 0.45),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _NovaTechFooter extends StatelessWidget {
  const _NovaTechFooter({required this.onDark});

  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Text(
      'NOVA TECH',
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.w300,
        letterSpacing: 4.2,
        height: 1,
        color: onDark
            ? FunetColors.white.withOpacity(0.62)
            : FunetColors.black.withOpacity(0.42),
      ),
    );
  }
}

class _GlowRingPainter extends CustomPainter {
  _GlowRingPainter({required this.strength, required this.color});

  final double strength;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.42;

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withOpacity(0.55 * strength),
          color.withOpacity(0.22 * strength),
          Colors.transparent,
        ],
        stops: const [0.45, 0.72, 1],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.35))
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 18 * strength);

    canvas.drawCircle(center, radius * 1.15, glowPaint);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2 + 2.8 * strength
      ..color = color.withOpacity(0.35 + 0.55 * strength)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * strength);

    canvas.drawCircle(center, radius, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _GlowRingPainter oldDelegate) {
    return oldDelegate.strength != strength || oldDelegate.color != color;
  }
}

class _RipplePainter extends CustomPainter {
  _RipplePainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.shortestSide * 0.55;

    for (var i = 0; i < 3; i++) {
      final wave = ((progress * 1.25) - i * 0.22).clamp(0.0, 1.0);
      if (wave <= 0) continue;

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4 * (1 - wave * 0.65)
        ..color = color.withOpacity(0.28 * (1 - wave));

      canvas.drawCircle(center, maxRadius * (0.55 + wave * 0.55), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RipplePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

class _LightBurstOverlay extends StatelessWidget {
  const _LightBurstOverlay({required this.strength});

  final double strength;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: _LightBurstPainter(strength: strength),
        size: Size.infinite,
      ),
    );
  }
}

class _LightBurstPainter extends CustomPainter {
  _LightBurstPainter({required this.strength});

  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxExtent = size.shortestSide * 0.85 * strength;

    final wash = Paint()
      ..shader = RadialGradient(
        colors: [
          FunetColors.logoBlue.withOpacity(0.38 * strength),
          FunetColors.white.withOpacity(0.18 * strength),
          Colors.transparent,
        ],
        stops: const [0, 0.45, 1],
      ).createShader(Rect.fromCircle(center: center, radius: maxExtent));

    canvas.drawCircle(center, maxExtent, wash);

    final rayCount = 8;
    for (var i = 0; i < rayCount; i++) {
      final angle = (i / rayCount) * math.pi * 2;
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(
          center.dx + math.cos(angle) * maxExtent * 1.05,
          center.dy + math.sin(angle) * maxExtent * 1.05,
        );

      final rayPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2 + 2.4 * strength
        ..color = FunetColors.logoBlue.withOpacity(0.12 * strength)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

      canvas.drawPath(path, rayPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LightBurstPainter oldDelegate) {
    return oldDelegate.strength != strength;
  }
}
