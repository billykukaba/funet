import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Signatures de célébration FUNET — même qualité, identité distincte.
enum FunetCelebrationSignature {
  /// Like : petits cœurs rouges + étoiles or, mélange organique.
  like,

  /// Favori : étoiles or + étincelles discrètes.
  favorite,

  /// Commentaire : points doux, montée légère.
  comment,

  /// Partage / surprise : micro-burst blanc + or pâle.
  share,

  /// Abonnement : étoiles or + particules lumineuses.
  follow,
}

enum FunetParticleKind { heart, star, spark, softDot }

/// Paramètres motion de célébration (source unique).
abstract final class FunetCelebration {
  static const Duration like = Duration(milliseconds: 520);
  static const Duration favorite = Duration(milliseconds: 460);
  static const Duration soft = Duration(milliseconds: 400);
  static const Duration follow = Duration(milliseconds: 560);

  /// Pic de scale Like — dépasse le cercle, reste raffiné.
  static const double likePeakScale = 1.52;

  static const double favoritePeakScale = 1.28;
  static const double followPeakScale = 1.06;

  static int particleBudget(FunetCelebrationSignature signature, bool reduce) {
    if (reduce) return 0;
    return switch (signature) {
      FunetCelebrationSignature.like => 12,
      FunetCelebrationSignature.favorite => 9,
      FunetCelebrationSignature.comment => 7,
      FunetCelebrationSignature.share => 8,
      FunetCelebrationSignature.follow => 11,
    };
  }

  static List<FunetParticleSpec> particlesFor(
    FunetCelebrationSignature signature, {
    required bool reduce,
    int seed = 17,
  }) {
    final n = particleBudget(signature, reduce);
    if (n == 0) return const [];
    final rng = math.Random(seed);
    return switch (signature) {
      FunetCelebrationSignature.like => _likeParticles(rng, n),
      FunetCelebrationSignature.favorite => _favoriteParticles(rng, n),
      FunetCelebrationSignature.comment => _commentParticles(rng, n),
      FunetCelebrationSignature.share => _shareParticles(rng, n),
      FunetCelebrationSignature.follow => _followParticles(rng, n),
    };
  }

  static List<FunetParticleSpec> _likeParticles(math.Random rng, int n) {
    // Mélange cœurs / étoiles — jamais regroupés par type.
    final out = <FunetParticleSpec>[];
    for (var i = 0; i < n; i++) {
      // Alternance cœur/étoile + bruit d’angle → mélange organique.
      final isHeart = i.isEven;
      final base = (i / n) * math.pi * 2;
      final angle = base + (rng.nextDouble() - 0.5) * 0.55;
      out.add(
        FunetParticleSpec(
          kind: isHeart ? FunetParticleKind.heart : FunetParticleKind.star,
          angle: angle,
          distance: 0.72 + rng.nextDouble() * 0.55,
          size: isHeart
              ? 5.5 + rng.nextDouble() * 3.5
              : 4.5 + rng.nextDouble() * 3.2,
          spin: (rng.nextDouble() - 0.5) * 0.9,
          birth: 0.02 + rng.nextDouble() * 0.12,
          color: isHeart
              ? FunetColors.likeRed
              : FunetColors.favoriteGold.withOpacity(0.95),
        ),
      );
    }
    return out;
  }

  static List<FunetParticleSpec> _favoriteParticles(math.Random rng, int n) {
    return List.generate(n, (i) {
      final base = (i / n) * math.pi * 2;
      final angle = base + (rng.nextDouble() - 0.5) * 0.7;
      final star = i % 3 != 2;
      return FunetParticleSpec(
        kind: star ? FunetParticleKind.star : FunetParticleKind.spark,
        angle: angle,
        distance: 0.55 + rng.nextDouble() * 0.5,
        size: star ? 4.2 + rng.nextDouble() * 3.0 : 2.2 + rng.nextDouble() * 1.6,
        spin: (rng.nextDouble() - 0.5) * 1.1,
        birth: rng.nextDouble() * 0.1,
        color: FunetColors.favoriteGold.withOpacity(star ? 0.95 : 0.7),
      );
    });
  }

  static List<FunetParticleSpec> _commentParticles(math.Random rng, int n) {
    return List.generate(n, (i) {
      // Montée légère + dispersion.
      final angle = -math.pi / 2 + (rng.nextDouble() - 0.5) * 1.4;
      return FunetParticleSpec(
        kind: FunetParticleKind.softDot,
        angle: angle,
        distance: 0.45 + rng.nextDouble() * 0.45,
        size: 2.0 + rng.nextDouble() * 2.2,
        spin: 0,
        birth: rng.nextDouble() * 0.08,
        color: Colors.white.withOpacity(0.75),
      );
    });
  }

  static List<FunetParticleSpec> _shareParticles(math.Random rng, int n) {
    return List.generate(n, (i) {
      final base = (i / n) * math.pi * 2;
      final angle = base + (rng.nextDouble() - 0.5) * 0.8;
      final gold = i.isOdd;
      return FunetParticleSpec(
        kind: gold ? FunetParticleKind.spark : FunetParticleKind.softDot,
        angle: angle,
        distance: 0.5 + rng.nextDouble() * 0.55,
        size: 2.0 + rng.nextDouble() * 2.4,
        spin: (rng.nextDouble() - 0.5) * 0.6,
        birth: rng.nextDouble() * 0.1,
        color: gold
            ? FunetColors.favoriteGold.withOpacity(0.75)
            : Colors.white.withOpacity(0.7),
      );
    });
  }

  static List<FunetParticleSpec> _followParticles(math.Random rng, int n) {
    return List.generate(n, (i) {
      final base = (i / n) * math.pi * 2;
      final angle = base + (rng.nextDouble() - 0.5) * 0.65;
      final star = i % 3 != 1;
      return FunetParticleSpec(
        kind: star ? FunetParticleKind.star : FunetParticleKind.spark,
        angle: angle,
        distance: 0.85 + rng.nextDouble() * 0.7,
        size: star ? 4.0 + rng.nextDouble() * 3.5 : 2.0 + rng.nextDouble() * 1.8,
        spin: (rng.nextDouble() - 0.5) * 1.0,
        birth: rng.nextDouble() * 0.12,
        color: FunetColors.favoriteGold.withOpacity(star ? 0.95 : 0.65),
      );
    });
  }

  /// Scale cœur Like : grow → dépassement → settle.
  static double likeIconScale(double t) {
    if (t <= 0) return 1;
    if (t < 0.28) {
      final u = Curves.easeOutCubic.transform(t / 0.28);
      return ui.lerpDouble(1.0, likePeakScale * 0.92, u)!;
    }
    if (t < 0.42) {
      final u = Curves.easeOut.transform((t - 0.28) / 0.14);
      return ui.lerpDouble(likePeakScale * 0.92, likePeakScale, u)!;
    }
    final u = Curves.easeOutCubic.transform(((t - 0.42) / 0.58).clamp(0.0, 1.0));
    return ui.lerpDouble(likePeakScale, 1.0, u)!;
  }

  static double favoriteIconScale(double t) {
    if (t < 0.38) {
      return ui.lerpDouble(
        1.0,
        favoritePeakScale,
        Curves.easeOutCubic.transform(t / 0.38),
      )!;
    }
    return ui.lerpDouble(
      favoritePeakScale,
      1.0,
      Curves.easeOutCubic.transform(((t - 0.38) / 0.62).clamp(0.0, 1.0)),
    )!;
  }

  static Duration durationFor(
    BuildContext context,
    FunetCelebrationSignature signature,
  ) {
    return FunetMotion.duration(context, rawDuration(signature));
  }

  static Duration rawDuration(FunetCelebrationSignature signature) {
    return switch (signature) {
      FunetCelebrationSignature.like => like,
      FunetCelebrationSignature.favorite => favorite,
      FunetCelebrationSignature.follow => follow,
      FunetCelebrationSignature.comment ||
      FunetCelebrationSignature.share =>
        soft,
    };
  }
}

class FunetParticleSpec {
  const FunetParticleSpec({
    required this.kind,
    required this.angle,
    required this.distance,
    required this.size,
    required this.spin,
    required this.birth,
    required this.color,
  });

  final FunetParticleKind kind;
  final double angle;
  final double distance;
  final double size;
  final double spin;
  final double birth;
  final Color color;
}

/// Peinture légère des particules (CustomPainter — pas de widgets par particule).
class FunetCelebrationPainter extends CustomPainter {
  FunetCelebrationPainter({
    required this.progress,
    required this.particles,
    required this.radius,
  });

  final double progress;
  final List<FunetParticleSpec> particles;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || particles.isEmpty) return;
    final center = Offset(size.width / 2, size.height / 2);

    for (final p in particles) {
      final local = ((progress - p.birth) / (1.0 - p.birth)).clamp(0.0, 1.0);
      if (local <= 0) continue;

      final ease = Curves.easeOutCubic.transform(local);
      final fade = (1.0 - Curves.easeIn.transform(local)).clamp(0.0, 1.0);
      if (fade < 0.02) continue;

      final dist = radius * p.distance * ease;
      final pos = Offset(
        center.dx + math.cos(p.angle) * dist,
        center.dy + math.sin(p.angle) * dist,
      );
      final pop = Curves.easeOut.transform((local / 0.22).clamp(0.0, 1.0));
      final sz = p.size * (0.55 + 0.45 * pop) * (1.0 - local * 0.25);
      final paint = Paint()
        ..color = p.color.withOpacity(p.color.opacity * fade)
        ..isAntiAlias = true
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.spin * ease);

      switch (p.kind) {
        case FunetParticleKind.heart:
          _paintHeart(canvas, sz, paint);
        case FunetParticleKind.star:
          _paintSparkle(canvas, sz, paint);
        case FunetParticleKind.spark:
          _paintSpark(canvas, sz, paint);
        case FunetParticleKind.softDot:
          canvas.drawCircle(Offset.zero, sz * 0.45, paint);
      }
      canvas.restore();
    }
  }

  void _paintHeart(Canvas canvas, double size, Paint paint) {
    final s = size * 0.55;
    final path = Path()
      ..moveTo(0, s * 0.35)
      ..cubicTo(-s * 1.1, -s * 0.35, -s * 0.55, -s * 1.05, 0, -s * 0.45)
      ..cubicTo(s * 0.55, -s * 1.05, s * 1.1, -s * 0.35, 0, s * 0.35);
    canvas.drawPath(path, paint);
  }

  /// Étoile 4 branches (sparkle luxe) — pas de caractère Unicode.
  void _paintSparkle(Canvas canvas, double size, Paint paint) {
    final r = size * 0.55;
    final path = Path();
    for (var i = 0; i < 4; i++) {
      final a = (i / 4) * math.pi * 2 - math.pi / 2;
      final tip = Offset(math.cos(a) * r, math.sin(a) * r);
      final midA = a + math.pi / 4;
      final waist = Offset(math.cos(midA) * r * 0.22, math.sin(midA) * r * 0.22);
      if (i == 0) {
        path.moveTo(tip.dx, tip.dy);
      } else {
        path.lineTo(tip.dx, tip.dy);
      }
      path.lineTo(waist.dx, waist.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _paintSpark(Canvas canvas, double size, Paint paint) {
    final w = size * 0.35;
    final h = size * 0.9;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        const Radius.circular(1),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: h, height: w),
        const Radius.circular(1),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant FunetCelebrationPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.radius != radius ||
        !identical(oldDelegate.particles, particles);
  }
}

/// Calque de particules centré — ne change pas le layout parent.
class FunetCelebrationLayer extends StatelessWidget {
  const FunetCelebrationLayer({
    super.key,
    required this.progress,
    required this.particles,
    required this.extent,
  });

  final double progress;
  final List<FunetParticleSpec> particles;
  final double extent;

  @override
  Widget build(BuildContext context) {
    if (particles.isEmpty || progress <= 0) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: CustomPaint(
        size: Size.square(extent),
        painter: FunetCelebrationPainter(
          progress: progress,
          particles: particles,
          radius: extent * 0.38,
        ),
      ),
    );
  }
}
