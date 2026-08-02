import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:funet/core/branding/funet_brand_assets.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Scénario d'ouverture FUNET (~8 s), sans bloquer si l'app est déjà prête.
class FunetSplashPage extends StatefulWidget {
  const FunetSplashPage({
    super.key,
    required this.onFinished,
    required this.isAppReady,
  });

  final VoidCallback onFinished;
  final bool isAppReady;

  /// Durée cinématique cible (phases 1 → 3) — courte, premium.
  static const cinematicDuration = Duration(milliseconds: 2800);

  /// Sortie anticipée possible après la phase marque FUNET (si déjà prêt).
  static const earlyExitAfter = Duration(milliseconds: 1600);

  @override
  State<FunetSplashPage> createState() => _FunetSplashPageState();
}

class _FunetSplashPageState extends State<FunetSplashPage>
    with TickerProviderStateMixin {
  late final AnimationController _timeline;
  late final AnimationController _spinner;
  late final AnimationController _ambientPulse;

  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _brandOpacity;
  late final Animation<double> _brandGlow;
  late final Animation<double> _loadingOpacity;

  var _finished = false;

  static const _logoSize = 168.0;

  @override
  void initState() {
    super.initState();

    _timeline = AnimationController(
      vsync: this,
      duration: FunetSplashPage.cinematicDuration,
    );

    _spinner = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _ambientPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    // Phase 1 — 0 → 2 s (0.0 → 0.25)
    _logoOpacity = CurvedAnimation(
      parent: _timeline,
      curve: const Interval(0.0, 0.18, curve: Curves.easeOutCubic),
    );
    _logoScale = Tween<double>(begin: 0.88, end: 1.0).animate(
      CurvedAnimation(
        parent: _timeline,
        curve: const Interval(0.0, 0.22, curve: Curves.easeOutCubic),
      ),
    );

    // Phase 2 — marque FUNET (0.25 → 0.625)
    _brandOpacity = CurvedAnimation(
      parent: _timeline,
      curve: const Interval(0.25, 0.38, curve: Curves.easeOutCubic),
    );
    _brandGlow = CurvedAnimation(
      parent: _timeline,
      curve: const Interval(0.28, 0.62, curve: Curves.easeInOut),
    );

    // Phase 3 — 5 → 8 s (0.625 → 1.0)
    _loadingOpacity = CurvedAnimation(
      parent: _timeline,
      curve: const Interval(0.625, 0.72, curve: Curves.easeOutCubic),
    );

    _timeline.addListener(_onTimelineTick);
    _timeline.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (!_spinner.isAnimating) _spinner.repeat();
        _tryFinish();
      }
    });

    SchedulerBinding.instance.scheduleFrameCallback((_) {
      if (!mounted) return;
      _timeline.forward();
    });
  }

  @override
  void didUpdateWidget(covariant FunetSplashPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isAppReady && !oldWidget.isAppReady) {
      _tryFinish();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(
      const AssetImage(FunetBrandAssets.officialLogo),
      context,
    );
  }

  void _onTimelineTick() {
    if (_timeline.value >= 0.625 && !_spinner.isAnimating) {
      _spinner.repeat();
    }
    _tryFinish();
  }

  void _tryFinish() {
    if (_finished || !mounted || !widget.isAppReady) return;

    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce) {
      _finished = true;
      widget.onFinished();
      return;
    }

    final elapsedMs =
        (_timeline.value * FunetSplashPage.cinematicDuration.inMilliseconds)
            .round();
    final pastEarlyExit =
        elapsedMs >= FunetSplashPage.earlyExitAfter.inMilliseconds;
    final cinematicDone = _timeline.status == AnimationStatus.completed;

    // Prêt avant la fin cinématique → sortie après earlyExit, sans bloquer.
    // Sinon spinner jusqu'à readiness.
    if (!pastEarlyExit && !cinematicDone) return;

    _finished = true;
    widget.onFinished();
  }

  @override
  void dispose() {
    _timeline.removeListener(_onTimelineTick);
    _timeline.dispose();
    _spinner.dispose();
    _ambientPulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.isAppReady) _tryFinish();
      });
      return ColoredBox(
        color: FunetColors.black,
        child: Center(
          child: Image.asset(
            FunetBrandAssets.officialLogo,
            width: _logoSize,
            height: _logoSize,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      );
    }

    return ColoredBox(
      color: FunetColors.black,
      child: AnimatedBuilder(
        animation: Listenable.merge([_timeline, _spinner, _ambientPulse]),
        builder: (context, _) {
          final ambient = 0.35 + _ambientPulse.value * 0.45;
          final showBrand = _brandOpacity.value > 0.01;
          final showLoading = _loadingOpacity.value > 0.01 ||
              _timeline.status == AnimationStatus.completed;

          return Stack(
            fit: StackFit.expand,
            children: [
              if (showBrand)
                _SubtleAmbientGlow(
                  strength: _brandGlow.value * ambient * 0.55,
                ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Opacity(
                      opacity: _logoOpacity.value.clamp(0.0, 1.0),
                      child: Transform.scale(
                        scale: _logoScale.value *
                            (1.0 + _ambientPulse.value * 0.025),
                        child: Image.asset(
                          FunetBrandAssets.officialLogo,
                          width: _logoSize,
                          height: _logoSize,
                          fit: BoxFit.contain,
                          filterQuality: FilterQuality.high,
                          gaplessPlayback: true,
                        ),
                      ),
                    ),
                    if (showLoading) ...[
                      SizedBox(
                        height: 36 * _loadingOpacity.value.clamp(0.4, 1.0),
                      ),
                      Opacity(
                        opacity: _loadingOpacity.value.clamp(0.0, 1.0),
                        child: Column(
                          children: [
                            _FunetSpinner(
                              progress: _spinner.value,
                              size: 34,
                            ),
                            const SizedBox(height: 18),
                            Text(
                              'Préparation de votre expérience...',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                letterSpacing: 0.3,
                                color: FunetColors.white.withOpacity(0.62),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (showBrand)
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: 36,
                  child: Opacity(
                    opacity: _brandOpacity.value.clamp(0.0, 1.0),
                    child: _FunetBrandFooter(
                      glow: _brandGlow.value * ambient,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FunetBrandFooter extends StatelessWidget {
  const _FunetBrandFooter({required this.glow});

  final double glow;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'FUNET',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w300,
            letterSpacing: 5.5,
            height: 1.1,
            color: FunetColors.white.withOpacity(0.78),
            shadows: [
              Shadow(
                color: FunetColors.logoBlue.withOpacity(0.22 * glow),
                blurRadius: 12 * glow,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: 42 + 18 * glow,
          height: 1.2,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                FunetColors.logoBlue.withOpacity(0.55 * glow.clamp(0.2, 1.0)),
                FunetColors.white.withOpacity(0.35 * glow.clamp(0.2, 1.0)),
                FunetColors.logoBlue.withOpacity(0.55 * glow.clamp(0.2, 1.0)),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SubtleAmbientGlow extends StatelessWidget {
  const _SubtleAmbientGlow({required this.strength});

  final double strength;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.15),
            radius: 0.85,
            colors: [
              FunetColors.logoBlue.withOpacity(0.10 * strength),
              FunetColors.logoBlue.withOpacity(0.03 * strength),
              Colors.transparent,
            ],
            stops: const [0.0, 0.45, 1.0],
          ),
        ),
      ),
    );
  }
}

class _FunetSpinner extends StatelessWidget {
  const _FunetSpinner({required this.progress, required this.size});

  final double progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SpinnerPainter(progress: progress),
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  _SpinnerPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2 - 2;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..color = FunetColors.white.withOpacity(0.12);
    canvas.drawCircle(center, radius, track);

    final start = progress * math.pi * 2;
    const sweep = math.pi * 1.35;

    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..color = FunetColors.logoBlue;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      arc,
    );

    final tip = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..color = FunetColors.white.withOpacity(0.85);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start + sweep - 0.25,
      0.25,
      false,
      tip,
    );
  }

  @override
  bool shouldRepaint(covariant _SpinnerPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
