import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// ===============================================================
/// FUNET — SIGNATURE VISUELLE OFFICIELLE
/// ===============================================================
///
/// Mot-symbole « FUNET » (bleu électrique, glyphes géométriques) +
/// symbole Wi-Fi (blanc). Dessin progressif via [PathMetric].
///
/// - [height] pilote l’échelle globale (projections proportionnelles).
/// - [animate] false → état final immédiat.
/// - [animate] true → introduction cinématique en 5 phases (une fois).
/// ===============================================================
class FunetOfficialSignature extends StatefulWidget {
  const FunetOfficialSignature({
    super.key,
    this.height = 36,
    this.animate = false,
    this.showGlow = true,
    this.semanticLabel = 'FUNET',
  });

  /// Hauteur visuelle du mot-symbole (le Wi-Fi suit proportionnellement).
  final double height;

  /// Lance l’animation de dessin (une fois). Respecte [FunetMotion.reduce].
  final bool animate;

  /// Halo bleu subtil. Désactivable pour un rendu ultra-net.
  final bool showGlow;

  final String semanticLabel;

  @override
  State<FunetOfficialSignature> createState() => FunetOfficialSignatureState();
}

/// État public pour relancer l’animation (tests / intégrations futures).
class FunetOfficialSignatureState extends State<FunetOfficialSignature>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  /// Progression globale 0→1 du dessin.
  AnimationController get controller => _controller;

  /// Phase 1 — premier trait / pointe lumineuse.
  late final Animation<double> _spark;

  /// Phase 2 — dessin des lettres F→U→N→E→T.
  late final Animation<double> _letters;

  /// Phase 3 — finition mot + reflet.
  late final Animation<double> _wordFinish;

  /// Phase 4 — dessin Wi-Fi.
  late final Animation<double> _wifi;

  /// Phase 5 — lueur cinématique puis repos.
  late final Animation<double> _settle;

  /// Durée cinématique du dessin progressif.
  static const Duration duration = Duration(milliseconds: 2200);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: duration);

    _spark = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.10, curve: Curves.easeOutCubic),
    );
    _letters = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.04, 0.58, curve: Curves.linear),
    );
    _wordFinish = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.52, 0.70, curve: Curves.easeInOutCubic),
    );
    _wifi = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.62, 0.86, curve: Curves.easeOutCubic),
    );
    _settle = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.80, 1.0, curve: Curves.easeOutCubic),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_shouldAnimate) {
        _controller.forward(from: 0);
      } else {
        _controller.value = 1;
      }
    });
  }

  bool get _shouldAnimate {
    if (!widget.animate) return false;
    return !FunetMotion.reduce(context);
  }

  /// Relance l’animation si [animate] est actif et les animations autorisées.
  /// Sinon affiche l’état final (comportement prévisible).
  void play() {
    if (!_shouldAnimate) {
      _controller.value = 1;
      return;
    }
    _controller.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant FunetOfficialSignature oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate == oldWidget.animate) return;
    if (widget.animate && _shouldAnimate) {
      _controller.forward(from: 0);
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = widget.height.clamp(12.0, 140.0);
    // Mot-symbole imposant : occupe presque toute la hauteur.
    final wordH = h;
    final wordW = FunetWordmarkGeometry.intrinsicWidthFor(wordH);
    // Wi-Fi proche du mot — proportion de hauteur, pas de gap fixe px.
    final wifiH = h * 0.90;
    final wifiW = wifiH * 0.76;
    final gap = (h * 0.055).clamp(1.5, 8.0);
    final reduce = FunetMotion.reduce(context);
    final glowOn = widget.showGlow && !reduce;
    // À petite taille : halo plus discret pour préserver la lisibilité.
    final sizeGlow = h < 26 ? 0.42 : (h < 40 ? 0.72 : 1.0);

    return Semantics(
      label: widget.semanticLabel,
      image: true,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final lettersT = _controller.value >= 1 ? 1.0 : _letters.value;
            final wifiT = _controller.value >= 1 ? 1.0 : _wifi.value;
            final finishT = _controller.value >= 1 ? 1.0 : _wordFinish.value;
            final settleT = _controller.value >= 1 ? 1.0 : _settle.value;
            final sparkT = _controller.value >= 1 ? 1.0 : _spark.value;

            // Pic de lueur en fin de mot / phase 5, puis retour au repos.
            final finishPeak = math.sin(finishT * math.pi);
            final settlePeak = math.sin(settleT * math.pi) * (1.0 - settleT);
            final glowBoost = (1.0 +
                    (0.12 * finishPeak) +
                    (0.16 * settlePeak)) *
                sizeGlow;

            final tipActive = lettersT > 0.001 && lettersT < 0.985;

            return Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: wordW,
                  height: wordH,
                  child: CustomPaint(
                    isComplex: true,
                    willChange: widget.animate && _controller.isAnimating,
                    painter: FunetWordmarkDrawPainter(
                      progress: lettersT,
                      spark: sparkT,
                      finish: finishT,
                      glowOn: glowOn,
                      glowFactor: glowBoost,
                      showTip: tipActive && widget.animate && !reduce,
                      blue: FunetOfficialSignatureTokens.wordmarkColor,
                      cyan: FunetOfficialSignatureTokens.cyanGlow,
                      accent: FunetOfficialSignatureTokens.accentSoft,
                    ),
                  ),
                ),
                SizedBox(width: gap),
                Transform.translate(
                  offset: Offset(0, h * 0.01),
                  child: SizedBox(
                    width: wifiW,
                    height: wifiH,
                    child: CustomPaint(
                      painter: FunetWifiMarkPainter(
                        color: FunetOfficialSignatureTokens.wifiColor,
                        progress: wifiT,
                        glowOn: glowOn,
                        strokeWidth: (1.85 + (h / 60)).clamp(1.45, 2.85),
                        glowColor: FunetOfficialSignatureTokens.cyanGlow,
                        glowFactor: sizeGlow,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Géométrie logique du mot-symbole (unité = hauteur du glyphe).
abstract final class FunetWordmarkGeometry {
  FunetWordmarkGeometry._();

  /// Largeur d’un glyphe / hauteur.
  static const double letterAspect = 0.72;

  /// Espace inter-lettres / hauteur (serré, silhouette unifiée).
  static const double letterGap = 0.085;

  /// Épaisseur des fûts / hauteur (imposante, compteurs encore lisibles).
  static const double stemRatio = 0.205;

  static const int letterCount = 5;

  static double intrinsicWidthFor(double height) {
    final letterW = height * letterAspect;
    final gaps = height * letterGap * (letterCount - 1);
    return letterW * letterCount + gaps;
  }

  /// Progression 0→1 d’une lettre à partir de la progression globale lettres.
  static double letterProgress(double lettersT, int index) {
    // Chevauchement élégant : la suivante démarre avant la fin de la précédente.
    const span = 0.30;
    final start = index * 0.175;
    final end = start + span;
    if (lettersT <= start) return 0;
    if (lettersT >= end) return 1;
    final raw = (lettersT - start) / (end - start);
    return Curves.easeInOutCubic.transform(raw.clamp(0.0, 1.0));
  }
}

/// Dessin progressif du mot FUNET (glyphes géométriques + PathMetric).
class FunetWordmarkDrawPainter extends CustomPainter {
  const FunetWordmarkDrawPainter({
    required this.progress,
    required this.spark,
    required this.finish,
    required this.glowOn,
    required this.glowFactor,
    required this.showTip,
    required this.blue,
    required this.cyan,
    required this.accent,
  });

  final double progress;
  final double spark;
  final double finish;
  final bool glowOn;
  final double glowFactor;
  final bool showTip;
  final Color blue;
  final Color cyan;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final h = size.height;
    final letterW = h * FunetWordmarkGeometry.letterAspect;
    final gap = h * FunetWordmarkGeometry.letterGap;
    final stem = h * FunetWordmarkGeometry.stemRatio;

    // Halo de base sous le mot (profondeur contenue).
    if (glowOn && progress > 0.2) {
      final haloAlpha =
          (0.10 * progress * glowFactor).clamp(0.0, 0.18);
      final halo = Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * 0.48, h * 0.94),
          size.width * 0.48,
          [
            blue.withValues(alpha: haloAlpha),
            cyan.withValues(alpha: haloAlpha * 0.22),
            blue.withValues(alpha: 0),
          ],
          const [0.0, 0.42, 1.0],
        );
      canvas.drawRect(Offset.zero & size, halo);
    }

    Offset? tip;

    for (var i = 0; i < FunetWordmarkGeometry.letterCount; i++) {
      final lp = FunetWordmarkGeometry.letterProgress(progress, i);
      if (lp <= 0 && spark < 0.2 && i > 0) continue;

      final origin = Offset(i * (letterW + gap), 0);
      final glyph = _LetterGlyph.build(i, Size(letterW, h), stem);
      final drawnTip = _paintLetter(
        canvas,
        origin: origin,
        glyph: glyph,
        letterProgress: lp.clamp(0.0, 1.0),
        stem: stem,
      );
      if (drawnTip != null) tip = drawnTip;
    }

    // Phase 1 : pointe au début du premier tracé.
    if (showTip && progress < 0.08 && spark > 0) {
      final g0 = _LetterGlyph.build(0, Size(letterW, h), stem);
      final start = _pointAtLength(g0.drawPath.computeMetrics().toList(), 0);
      _drawTip(canvas, start, intensity: spark, height: h);
    } else if (showTip && tip != null) {
      final fade = progress > 0.92
          ? (1.0 - ((progress - 0.92) / 0.065)).clamp(0.0, 1.0)
          : 1.0;
      if (fade > 0.02) {
        _drawTip(canvas, tip, intensity: fade, height: h);
      }
    }

    // Reflet discret sous le mot (finition — bref, non permanent).
    if (glowOn && finish > 0.05 && finish < 0.98) {
      final a = 0.07 * math.sin(finish * math.pi) * glowFactor;
      final paint = Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, h * 0.90),
          Offset(0, h),
          [
            blue.withValues(alpha: a),
            blue.withValues(alpha: 0),
          ],
        );
      canvas.drawRect(
        Rect.fromLTWH(0, h * 0.86, size.width, h * 0.14),
        paint,
      );
    }
  }

  Offset? _paintLetter(
    Canvas canvas, {
    required Offset origin,
    required _LetterGlyph glyph,
    required double letterProgress,
    required double stem,
  }) {
    if (letterProgress <= 0) return null;

    canvas.save();
    canvas.translate(origin.dx, origin.dy);

    final metrics = glyph.drawPath.computeMetrics().toList();
    var totalLen = 0.0;
    for (final m in metrics) {
      totalLen += m.length;
    }
    if (totalLen <= 0) {
      canvas.restore();
      return null;
    }

    // Transition douce trait → forme finale (évite double contour / saut).
    final fillT = Curves.easeInOutCubic.transform(
      ((letterProgress - 0.58) / 0.42).clamp(0.0, 1.0),
    );
    final strokeAlpha = (1.0 - fillT * 0.97).clamp(0.0, 1.0);
    final drawLen = totalLen * letterProgress;
    final strokePath = _extractLength(metrics, drawLen);

    final gradientColors = [
      Color.lerp(cyan, blue, 0.45)!,
      blue,
      Color.lerp(blue, const Color(0xFF1286D4), 0.28)!,
    ];

    // Trait lumineux (s’efface quand le fill prend le relais).
    if (strokeAlpha > 0.02) {
      if (glowOn) {
        final glow = Paint()
          ..color = blue.withValues(alpha: 0.18 * glowFactor * strokeAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = stem * 1.08
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            (stem * 0.22).clamp(0.8, 6.0),
          );
        canvas.drawPath(strokePath, glow);
      }

      final body = Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, glyph.size.height),
          [
            gradientColors[0].withValues(alpha: strokeAlpha),
            gradientColors[1].withValues(alpha: strokeAlpha),
            gradientColors[2].withValues(alpha: strokeAlpha),
          ],
          const [0.0, 0.45, 1.0],
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = stem
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true;
      canvas.drawPath(strokePath, body);
    }

    // Forme typographique finale — seule source du rendu au repos.
    if (fillT > 0.01) {
      if (glowOn) {
        final soft = Paint()
          ..color = blue.withValues(alpha: 0.14 * glowFactor * fillT)
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            (stem * 0.28).clamp(1.0, 7.0),
          )
          ..style = PaintingStyle.fill;
        canvas.drawPath(glyph.fillPath, soft);
      }

      final fill = Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, glyph.size.height),
          [
            gradientColors[0].withValues(alpha: fillT),
            gradientColors[1].withValues(alpha: fillT),
            gradientColors[2].withValues(alpha: fillT),
          ],
          const [0.0, 0.48, 1.0],
        )
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;
      canvas.drawPath(glyph.fillPath, fill);

      // Contour cyan subtil — finition, pas un second glyphe.
      if (glowOn && fillT > 0.65) {
        final rim = Paint()
          ..color = cyan.withValues(alpha: 0.12 * fillT * glowFactor)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(0.7, stem * 0.055)
          ..isAntiAlias = true;
        canvas.drawPath(glyph.fillPath, rim);
      }
    }

    Offset? tip;
    if (letterProgress < 0.985 && strokeAlpha > 0.08) {
      tip = origin + _pointAtLength(metrics, drawLen);
    }

    canvas.restore();
    return tip;
  }

  Path _extractLength(List<ui.PathMetric> metrics, double length) {
    final out = Path();
    var remaining = length;
    for (final m in metrics) {
      if (remaining <= 0) break;
      final take = math.min(remaining, m.length);
      out.addPath(m.extractPath(0, take), Offset.zero);
      remaining -= take;
    }
    return out;
  }

  Offset _pointAtLength(List<ui.PathMetric> metrics, double length) {
    var remaining = length;
    for (final m in metrics) {
      if (remaining <= m.length) {
        final t = m.getTangentForOffset(remaining.clamp(0.0, m.length));
        return t?.position ?? Offset.zero;
      }
      remaining -= m.length;
    }
    if (metrics.isEmpty) return Offset.zero;
    final last = metrics.last;
    return last.getTangentForOffset(last.length)?.position ?? Offset.zero;
  }

  void _drawTip(
    Canvas canvas,
    Offset at, {
    required double intensity,
    required double height,
  }) {
    final i = intensity.clamp(0.0, 1.0);
    final r = (height * 0.055).clamp(2.2, 7.0);
    final outer = Paint()
      ..color = cyan.withValues(alpha: 0.42 * i)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 1.15);
    canvas.drawCircle(at, r * 1.15, outer);
    final mid = Paint()
      ..color = blue.withValues(alpha: 0.78 * i)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.45);
    canvas.drawCircle(at, r * 0.55, mid);
    final core = Paint()..color = Colors.white.withValues(alpha: 0.92 * i);
    canvas.drawCircle(at, r * 0.22, core);
  }

  @override
  bool shouldRepaint(covariant FunetWordmarkDrawPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.spark != spark ||
        oldDelegate.finish != finish ||
        oldDelegate.glowOn != glowOn ||
        oldDelegate.glowFactor != glowFactor ||
        oldDelegate.showTip != showTip ||
        oldDelegate.blue != blue ||
        oldDelegate.cyan != cyan;
  }
}

class _LetterGlyph {
  const _LetterGlyph({
    required this.size,
    required this.drawPath,
    required this.fillPath,
  });

  final Size size;
  final Path drawPath;
  final Path fillPath;

  static _LetterGlyph build(int index, Size size, double stem) {
    switch (index) {
      case 0:
        return _f(size, stem);
      case 1:
        return _u(size, stem);
      case 2:
        return _n(size, stem);
      case 3:
        return _e(size, stem);
      default:
        return _t(size, stem);
    }
  }

  static _LetterGlyph _f(Size s, double stem) {
    final w = s.width;
    final h = s.height;
    final bar = stem * 0.92;
    final x0 = w * 0.11;
    final x1 = x0 + stem;
    final top = h * 0.09;
    final midY = h * 0.455;
    final bot = h * 0.91;
    final rightTop = w * 0.90;
    final rightMid = w * 0.70;
    final cx = x0 + stem * 0.5;

    final fill = Path()
      ..moveTo(x0, top)
      ..lineTo(rightTop, top)
      ..lineTo(rightTop, top + bar)
      ..lineTo(x1, top + bar)
      ..lineTo(x1, midY)
      ..lineTo(rightMid, midY)
      ..lineTo(rightMid, midY + bar)
      ..lineTo(x1, midY + bar)
      ..lineTo(x1, bot)
      ..lineTo(x0, bot)
      ..close();

    // Stylet : fût bas→haut, barre haute, barre médiane (ordre lisible).
    final draw = Path()
      ..moveTo(cx, bot - stem * 0.08)
      ..lineTo(cx, top + bar * 0.5)
      ..lineTo(rightTop - stem * 0.12, top + bar * 0.5)
      ..moveTo(cx, midY + bar * 0.5)
      ..lineTo(rightMid - stem * 0.08, midY + bar * 0.5);

    return _LetterGlyph(size: s, drawPath: draw, fillPath: fill);
  }

  static _LetterGlyph _u(Size s, double stem) {
    final w = s.width;
    final h = s.height;
    final x0 = w * 0.13;
    final x1 = w * 0.87;
    final top = h * 0.09;
    final bot = h * 0.91;
    final outerR = (x1 - x0) * 0.50;
    final innerR = math.max(outerR - stem, stem * 0.55);
    final lc = x0 + stem * 0.5;
    final rc = x1 - stem * 0.5;

    final fill = Path()
      ..moveTo(x0, top)
      ..lineTo(x0 + stem, top)
      ..lineTo(x0 + stem, bot - outerR)
      ..arcToPoint(
        Offset(x1 - stem, bot - outerR),
        radius: Radius.circular(innerR),
        clockwise: false,
      )
      ..lineTo(x1 - stem, top)
      ..lineTo(x1, top)
      ..lineTo(x1, bot - outerR)
      ..arcToPoint(
        Offset(x0, bot - outerR),
        radius: Radius.circular(outerR),
        clockwise: true,
      )
      ..close();

    final draw = Path()
      ..moveTo(lc, top + stem * 0.12)
      ..lineTo(lc, bot - outerR)
      ..arcToPoint(
        Offset(rc, bot - outerR),
        radius: Radius.circular((outerR + innerR) * 0.5),
        clockwise: false,
      )
      ..lineTo(rc, top + stem * 0.12);

    return _LetterGlyph(size: s, drawPath: draw, fillPath: fill);
  }

  static _LetterGlyph _n(Size s, double stem) {
    final w = s.width;
    final h = s.height;
    final x0 = w * 0.11;
    final x1 = w * 0.89;
    final top = h * 0.09;
    final bot = h * 0.91;
    final l1 = x0 + stem;
    final r0 = x1 - stem;
    final lc = x0 + stem * 0.5;
    final rc = x1 - stem * 0.5;

    // Épaisseur diagonale calée sur le fût (évite pointes / faux « M »).
    final dx = r0 - l1;
    final dy = bot - top;
    final len = math.sqrt(dx * dx + dy * dy);
    final t = (stem * dy / math.max(len, 1)).clamp(stem * 0.85, stem * 1.25);

    final fill = Path()
      ..moveTo(x0, top)
      ..lineTo(l1, top)
      ..lineTo(l1, bot - t)
      ..lineTo(r0, top)
      ..lineTo(x1, top)
      ..lineTo(x1, bot)
      ..lineTo(r0, bot)
      ..lineTo(r0, top + t)
      ..lineTo(l1, bot)
      ..lineTo(x0, bot)
      ..close();

    // Stylet : fût gauche, diagonale \, fût droit (pointe en bas à droite).
    final draw = Path()
      ..moveTo(lc, top + stem * 0.1)
      ..lineTo(lc, bot - stem * 0.1)
      ..moveTo(lc, top + stem * 0.12)
      ..lineTo(rc, bot - stem * 0.12)
      ..moveTo(rc, top + stem * 0.1)
      ..lineTo(rc, bot - stem * 0.1);

    return _LetterGlyph(size: s, drawPath: draw, fillPath: fill);
  }

  static _LetterGlyph _e(Size s, double stem) {
    final w = s.width;
    final h = s.height;
    final bar = stem * 0.92;
    final x0 = w * 0.11;
    final x1 = x0 + stem;
    final top = h * 0.09;
    final midY = h * 0.455;
    final bot = h * 0.91;
    final rightTop = w * 0.90;
    final rightMid = w * 0.68;
    final rightBot = w * 0.90;
    final cx = x0 + stem * 0.5;

    final fill = Path()
      ..moveTo(x0, top)
      ..lineTo(rightTop, top)
      ..lineTo(rightTop, top + bar)
      ..lineTo(x1, top + bar)
      ..lineTo(x1, midY)
      ..lineTo(rightMid, midY)
      ..lineTo(rightMid, midY + bar)
      ..lineTo(x1, midY + bar)
      ..lineTo(x1, bot - bar)
      ..lineTo(rightBot, bot - bar)
      ..lineTo(rightBot, bot)
      ..lineTo(x0, bot)
      ..close();

    final draw = Path()
      ..moveTo(cx, bot - stem * 0.08)
      ..lineTo(cx, top + bar * 0.5)
      ..lineTo(rightTop - stem * 0.12, top + bar * 0.5)
      ..moveTo(cx, midY + bar * 0.5)
      ..lineTo(rightMid - stem * 0.08, midY + bar * 0.5)
      ..moveTo(cx, bot - bar * 0.5)
      ..lineTo(rightBot - stem * 0.12, bot - bar * 0.5);

    return _LetterGlyph(size: s, drawPath: draw, fillPath: fill);
  }

  static _LetterGlyph _t(Size s, double stem) {
    final w = s.width;
    final h = s.height;
    final bar = stem * 0.92;
    final top = h * 0.09;
    final bot = h * 0.91;
    final left = w * 0.09;
    final right = w * 0.91;
    final cx = w * 0.5;
    final half = stem * 0.5;

    final fill = Path()
      ..moveTo(left, top)
      ..lineTo(right, top)
      ..lineTo(right, top + bar)
      ..lineTo(cx + half, top + bar)
      ..lineTo(cx + half, bot)
      ..lineTo(cx - half, bot)
      ..lineTo(cx - half, top + bar)
      ..lineTo(left, top + bar)
      ..close();

    // Stylet : barre puis fût (aligné sur le fill).
    final draw = Path()
      ..moveTo(left + stem * 0.08, top + bar * 0.5)
      ..lineTo(right - stem * 0.08, top + bar * 0.5)
      ..moveTo(cx, top + bar * 0.5)
      ..lineTo(cx, bot - stem * 0.08);

    return _LetterGlyph(size: s, drawPath: draw, fillPath: fill);
  }
}

/// Balayage lumineux discret (conservé pour finitions / tests).
class FunetSignatureShinePainter extends CustomPainter {
  const FunetSignatureShinePainter({
    required this.progress,
    required this.intensity,
    required this.blue,
    required this.cyan,
  });

  final double progress;
  final double intensity;
  final Color blue;
  final Color cyan;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || intensity <= 0) return;

    final bandW = size.width * 0.28;
    final x = (progress * (size.width + bandW)) - bandW;

    final rect = Rect.fromLTWH(x, 0, bandW, size.height);
    final paint = Paint()
      ..blendMode = BlendMode.plus
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          blue.withValues(alpha: 0),
          blue.withValues(alpha: 0.22 * intensity),
          cyan.withValues(alpha: 0.32 * intensity),
          Colors.white.withValues(alpha: 0.18 * intensity),
          cyan.withValues(alpha: 0.22 * intensity),
          blue.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.28, 0.48, 0.55, 0.72, 1.0],
      ).createShader(rect);

    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(rect, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant FunetSignatureShinePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.intensity != intensity ||
        oldDelegate.blue != blue ||
        oldDelegate.cyan != cyan;
  }
}

/// Symbole Wi-Fi officiel — arcs + point, révélation progressive.
///
/// Dessiné sur une grille logique 24×24, mis à l’échelle par [CustomPaint.size].
class FunetWifiMarkPainter extends CustomPainter {
  const FunetWifiMarkPainter({
    required this.color,
    this.progress = 1.0,
    this.glowOn = false,
    this.strokeWidth = 2.05,
    this.glowColor = FunetOfficialSignatureTokens.cyanGlow,
    this.glowFactor = 1.0,
  });

  final Color color;
  final double progress;
  final bool glowOn;
  final double strokeWidth;
  final Color glowColor;
  final double glowFactor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || progress <= 0) return;

    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);

    // Centre optique + rayons équidistants (symétrie / régularité).
    const center = Offset(12, 19.2);
    const sweep = 1.46;
    const arcs = <double>[10.1, 7.0, 3.9];

    // Arcs : extérieur → intérieur (0→0.78), point (0.78→1).
    final arcPhase = (progress / 0.78).clamp(0.0, 1.0);
    final dotPhase = ((progress - 0.78) / 0.22).clamp(0.0, 1.0);

    for (var i = 0; i < arcs.length; i++) {
      final start = i / arcs.length;
      final end = (i + 1) / arcs.length;
      final t = ((arcPhase - start) / (end - start)).clamp(0.0, 1.0);
      if (t <= 0) continue;

      final path = Path()
        ..addArc(
          Rect.fromCircle(center: center, radius: arcs[i]),
          -math.pi / 2 - sweep / 2,
          sweep * Curves.easeOutCubic.transform(t),
        );

      if (glowOn && glowFactor > 0.05) {
        final glow = Paint()
          ..color = glowColor.withValues(alpha: 0.22 * t * glowFactor)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth * 1.2
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.4);
        canvas.drawPath(path, glow);
      }

      final paint = Paint()
        ..color = color.withValues(alpha: 0.25 + 0.75 * t)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true;
      canvas.drawPath(path, paint);
    }

    if (dotPhase > 0) {
      final dotR = (1.40 + strokeWidth * 0.04).clamp(1.25, 1.75) * dotPhase;
      if (glowOn && glowFactor > 0.05) {
        final glow = Paint()
          ..color = glowColor.withValues(alpha: 0.28 * dotPhase * glowFactor)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6);
        canvas.drawCircle(center, dotR * 1.45, glow);
      }
      final dot = Paint()
        ..color = color.withValues(alpha: dotPhase)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;
      canvas.drawCircle(center, dotR, dot);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant FunetWifiMarkPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.progress != progress ||
        oldDelegate.glowOn != glowOn ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.glowColor != glowColor ||
        oldDelegate.glowFactor != glowFactor;
  }
}

/// Tokens de référence pour tests / documentation (pas de thème global).
abstract final class FunetOfficialSignatureTokens {
  FunetOfficialSignatureTokens._();

  /// Bleu principal officiel FUNET (#19A9FF).
  static const Color wordmarkColor = FunetColors.primary;

  static const Color wifiColor = FunetColors.white;

  /// Cyan lumineux — reflet / accent (#42E8F5).
  static const Color cyanGlow = Color(0xFF42E8F5);

  /// Contribution secondaire au halo (palette existante).
  static const Color accentSoft = FunetColors.secondary;

  static const Color brandAccent = FunetColorRoles.brandAccent;

  /// Mot-symbole exact.
  static const String wordmark = 'FUNET';
}
