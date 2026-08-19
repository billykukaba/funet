import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Effets plein écran premium FUNET (pas de gros emoji).
enum FunetChatScreenEffect {
  none,
  fireworks,
  confetti,
  stars,
  hearts,
  aurora,
  energyPulse,
  wave,
  goldenSpark,
}

/// Contrôleur d’effets conversationnels.
class FunetChatEffectController extends ChangeNotifier {
  FunetChatEffectController._();
  static final instance = FunetChatEffectController._();

  FunetChatScreenEffect _effect = FunetChatScreenEffect.none;
  int _seed = 0;
  Offset? _origin;

  FunetChatScreenEffect get effect => _effect;
  int get seed => _seed;
  Offset? get origin => _origin;

  void play(
    FunetChatScreenEffect effect, {
    Offset? origin,
  }) {
    if (effect == FunetChatScreenEffect.none) return;
    _effect = effect;
    _origin = origin;
    _seed = DateTime.now().millisecondsSinceEpoch;
    notifyListeners();
  }

  void clear() {
    if (_effect == FunetChatScreenEffect.none) return;
    _effect = FunetChatScreenEffect.none;
    _origin = null;
    notifyListeners();
  }

  /// Heuristique légère — évite le spam.
  static FunetChatScreenEffect? suggestFromText(String text) {
    final t = text.toLowerCase().trim();
    if (t.isEmpty) return null;
    if (RegExp(r'f[eé]licitations|bravo|anniversaire|congratulations')
        .hasMatch(t)) {
      return FunetChatScreenEffect.confetti;
    }
    if (RegExp(r'merci|thank').hasMatch(t)) {
      return FunetChatScreenEffect.goldenSpark;
    }
    if (t.contains('❤️') || t.contains('amour') || t.contains('love')) {
      return FunetChatScreenEffect.hearts;
    }
    return null;
  }
}

/// Overlay plein écran — particules élégantes, jamais un emoji géant.
class FunetChatEffectOverlay extends StatefulWidget {
  const FunetChatEffectOverlay({super.key});

  @override
  State<FunetChatEffectOverlay> createState() => _FunetChatEffectOverlayState();
}

class _FunetChatEffectOverlayState extends State<FunetChatEffectOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  FunetChatScreenEffect _playing = FunetChatScreenEffect.none;
  int _seed = 0;
  Offset? _origin;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    FunetChatEffectController.instance.addListener(_onCtrl);
  }

  void _onCtrl() {
    final ctrl = FunetChatEffectController.instance;
    if (ctrl.effect == FunetChatScreenEffect.none) return;
    if (!mounted) return;
    setState(() {
      _playing = ctrl.effect;
      _seed = ctrl.seed;
      _origin = ctrl.origin;
    });
    _c.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() => _playing = FunetChatScreenEffect.none);
      FunetChatEffectController.instance.clear();
    });
  }

  @override
  void dispose() {
    FunetChatEffectController.instance.removeListener(_onCtrl);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_playing == FunetChatScreenEffect.none) {
      return const SizedBox.shrink();
    }
    if (FunetMotion.reduce(context)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          return CustomPaint(
            painter: _ScreenEffectPainter(
              effect: _playing,
              t: Curves.easeOutCubic.transform(_c.value),
              seed: _seed,
              origin: _origin,
            ),
            child: const SizedBox.expand(),
          );
        },
      ),
    );
  }
}

class _ScreenEffectPainter extends CustomPainter {
  _ScreenEffectPainter({
    required this.effect,
    required this.t,
    required this.seed,
    this.origin,
  });

  final FunetChatScreenEffect effect;
  final double t;
  final int seed;
  final Offset? origin;

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(seed);
    final origin = this.origin ?? Offset(size.width * 0.5, size.height * 0.72);
    final fade = (1 - t).clamp(0.0, 1.0);

    switch (effect) {
      case FunetChatScreenEffect.fireworks:
      case FunetChatScreenEffect.stars:
      case FunetChatScreenEffect.goldenSpark:
        _burst(canvas, size, rng, origin, fade, goldBias: true);
      case FunetChatScreenEffect.confetti:
        _confetti(canvas, size, rng, fade);
      case FunetChatScreenEffect.hearts:
        _hearts(canvas, size, rng, origin, fade);
      case FunetChatScreenEffect.aurora:
      case FunetChatScreenEffect.wave:
        _wave(canvas, size, fade);
      case FunetChatScreenEffect.energyPulse:
        _pulse(canvas, origin, fade, size);
      case FunetChatScreenEffect.none:
        break;
    }
  }

  void _burst(
    Canvas canvas,
    Size size,
    math.Random rng,
    Offset origin,
    double fade, {
    bool goldBias = false,
  }) {
    final n = 28;
    for (var i = 0; i < n; i++) {
      final a = (i / n) * math.pi * 2 + rng.nextDouble() * 0.2;
      final d = (40 + rng.nextDouble() * 120) * t;
      final p = origin + Offset(math.cos(a) * d, math.sin(a) * d);
      final r = 1.5 + rng.nextDouble() * 2.5;
      final color = goldBias && i.isEven
          ? FunetColors.favoriteGold.withOpacity(0.75 * fade)
          : Color.lerp(
              const Color(0xFF80C8FF),
              const Color(0xFFC4A0FF),
              rng.nextDouble(),
            )!
              .withOpacity(0.7 * fade);
      canvas.drawCircle(p, r, Paint()..color = color);
    }
  }

  void _confetti(Canvas canvas, Size size, math.Random rng, double fade) {
    for (var i = 0; i < 36; i++) {
      final x = rng.nextDouble() * size.width;
      final y = -20 + (size.height + 40) * (t * (0.55 + rng.nextDouble() * 0.45));
      final w = 3.0 + rng.nextDouble() * 4;
      final h = 6.0 + rng.nextDouble() * 5;
      final color = [
        const Color(0xFF00A3FF),
        const Color(0xFF8B6CFF),
        FunetColors.favoriteGold,
        const Color(0xFFFF6B9A),
      ][i % 4]
          .withOpacity(0.65 * fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * 4 + i);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: w, height: h),
          const Radius.circular(1.5),
        ),
        Paint()..color = color,
      );
      canvas.restore();
    }
  }

  void _hearts(
    Canvas canvas,
    Size size,
    math.Random rng,
    Offset origin,
    double fade,
  ) {
    for (var i = 0; i < 14; i++) {
      final a = -math.pi / 2 + (rng.nextDouble() - 0.5) * 1.4;
      final d = (30 + rng.nextDouble() * 90) * t;
      final p = origin + Offset(math.cos(a) * d * 0.55, -d);
      final s = 3.5 + rng.nextDouble() * 3;
      _drawHeart(
        canvas,
        p,
        s,
        FunetColors.likeRed.withOpacity(0.7 * fade),
      );
    }
  }

  void _drawHeart(Canvas canvas, Offset c, double s, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy + s * 0.35)
      ..cubicTo(
        c.dx - s * 1.1,
        c.dy - s * 0.35,
        c.dx - s * 0.55,
        c.dy - s * 1.05,
        c.dx,
        c.dy - s * 0.45,
      )
      ..cubicTo(
        c.dx + s * 0.55,
        c.dy - s * 1.05,
        c.dx + s * 1.1,
        c.dy - s * 0.35,
        c.dx,
        c.dy + s * 0.35,
      );
    canvas.drawPath(path, Paint()..color = color);
  }

  void _wave(Canvas canvas, Size size, double fade) {
    final y = size.height * (0.2 + 0.6 * t);
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          const Color(0x0000A3FF),
          const Color(0x558B6CFF).withOpacity(0.45 * fade),
          const Color(0x0000A3FF),
        ],
      ).createShader(Rect.fromLTWH(0, y - 40, size.width, 80));
    canvas.drawRect(Rect.fromLTWH(0, y - 40, size.width, 80), paint);
  }

  void _pulse(Canvas canvas, Offset origin, double fade, Size size) {
    final r = (40 + 180 * t);
    canvas.drawCircle(
      origin,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * (1 - t)
        ..color = const Color(0xFF80C8FF).withOpacity(0.55 * fade),
    );
  }

  @override
  bool shouldRepaint(covariant _ScreenEffectPainter old) =>
      old.t != t || old.effect != effect || old.seed != seed;
}

/// Burst local autour d’une réaction (cœur premium, etc.).
class FunetChatReactionBurst extends StatefulWidget {
  const FunetChatReactionBurst({
    super.key,
    required this.emoji,
    required this.child,
  });

  final String emoji;
  final Widget child;

  @override
  State<FunetChatReactionBurst> createState() => _FunetChatReactionBurstState();
}

class _FunetChatReactionBurstState extends State<FunetChatReactionBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final raw = _c.value.clamp(0.0, 1.0);
        // 1 appear → 2 expand → 3 pulse → 4 settle
        final appear = Curves.easeOut.transform((raw / 0.22).clamp(0.0, 1.0));
        final expand = raw < 0.45
            ? 0.82 + 0.22 * Curves.easeOutCubic.transform((raw / 0.45).clamp(0.0, 1.0))
            : 1.04 - 0.04 * Curves.easeInOut.transform(((raw - 0.45) / 0.55).clamp(0.0, 1.0));
        final scale = expand.clamp(0.82, 1.05);
        return Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            if (!reduce && raw < 1)
              CustomPaint(
                size: const Size(64, 64),
                painter: _ReactionSparkPainter(
                  emoji: widget.emoji,
                  t: raw,
                ),
              ),
            Opacity(
              opacity: appear,
              child: Transform.scale(
                scale: scale,
                child: child,
              ),
            ),
          ],
        );
      },
      child: widget.child,
    );
  }
}

class _ReactionSparkPainter extends CustomPainter {
  _ReactionSparkPainter({required this.emoji, required this.t});

  final String emoji;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final fade = (1 - Curves.easeIn.transform(t)).clamp(0.0, 1.0);
    final kind = _ReactionKind.fromEmoji(emoji);

    switch (kind) {
      case _ReactionKind.heart:
        _hearts(canvas, c, fade);
      case _ReactionKind.laugh:
        _sparks(canvas, c, fade, const Color(0xFFFFC857), n: 10, spin: 1.2);
      case _ReactionKind.wow:
        _ring(canvas, c, fade, const Color(0xFF80C8FF));
      case _ReactionKind.sad:
        _rain(canvas, c, fade, const Color(0xFF7EB6FF));
      case _ReactionKind.fire:
        _sparks(canvas, c, fade, const Color(0xFFFF8A3D), n: 9, spin: 0.6);
      case _ReactionKind.star:
        _stars(canvas, c, fade);
      case _ReactionKind.thumb:
        _sparks(canvas, c, fade, const Color(0xFF80C8FF), n: 7, spin: 0.4);
    }
  }

  void _hearts(Canvas canvas, Offset c, double fade) {
    for (var i = 0; i < 6; i++) {
      final a = -1.2 + i * 0.4;
      final d = 10 + 20 * t;
      final p = c + Offset(math.cos(a) * d * 0.55, -d * 0.85);
      _miniHeart(canvas, p, 2.2 + (1 - t), FunetColors.likeRed.withOpacity(0.65 * fade));
    }
    _sparks(canvas, c, fade * 0.7, FunetColors.likeRed, n: 5, spin: 0.2);
  }

  void _miniHeart(Canvas canvas, Offset c, double s, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy + s * 0.35)
      ..cubicTo(c.dx - s, c.dy - s * 0.2, c.dx - s * 0.5, c.dy - s, c.dx, c.dy - s * 0.35)
      ..cubicTo(c.dx + s * 0.5, c.dy - s, c.dx + s, c.dy - s * 0.2, c.dx, c.dy + s * 0.35);
    canvas.drawPath(path, Paint()..color = color);
  }

  void _ring(Canvas canvas, Offset c, double fade, Color color) {
    final r = 8 + 22 * t;
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4 * (1 - t * 0.6)
        ..color = color.withOpacity(0.55 * fade),
    );
  }

  void _rain(Canvas canvas, Offset c, double fade, Color color) {
    for (var i = 0; i < 7; i++) {
      final x = c.dx - 14 + i * 4.5;
      final y = c.dy - 6 + 28 * t + (i % 3) * 2;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + 0.5, y + 5),
        Paint()
          ..color = color.withOpacity(0.5 * fade)
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _stars(Canvas canvas, Offset c, double fade) {
    for (var i = 0; i < 7; i++) {
      final a = (i / 7) * math.pi * 2 + t;
      final d = 10 + 20 * t;
      final p = c + Offset(math.cos(a) * d, math.sin(a) * d);
      canvas.drawCircle(
        p,
        1.2 + (1 - t),
        Paint()..color = FunetColors.favoriteGold.withOpacity(0.75 * fade),
      );
    }
  }

  void _sparks(
    Canvas canvas,
    Offset c,
    double fade,
    Color color, {
    required int n,
    required double spin,
  }) {
    for (var i = 0; i < n; i++) {
      final a = (i / n) * math.pi * 2 + t * spin;
      final d = 8 + 24 * t;
      final p = c + Offset(math.cos(a) * d, math.sin(a) * d);
      canvas.drawCircle(
        p,
        1.5 + (1 - t) * 1.1,
        Paint()..color = color.withOpacity(0.7 * fade),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ReactionSparkPainter old) =>
      old.t != t || old.emoji != emoji;
}

enum _ReactionKind {
  heart,
  laugh,
  wow,
  sad,
  fire,
  star,
  thumb;

  static _ReactionKind fromEmoji(String emoji) {
    if (emoji.contains('❤') || emoji == '❤️') return heart;
    if (emoji.contains('😂') || emoji.contains('😆')) return laugh;
    if (emoji.contains('😮') || emoji.contains('😲')) return wow;
    if (emoji.contains('😢') || emoji.contains('😭')) return sad;
    if (emoji.contains('🔥')) return fire;
    if (emoji.contains('⭐') || emoji.contains('🌟')) return star;
    return thumb;
  }
}
