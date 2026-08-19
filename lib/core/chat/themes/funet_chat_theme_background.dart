import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/chat/themes/funet_chat_theme.dart';
import 'package:funet/core/chat/themes/funet_chat_theme_store.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Fond conversationnel animé — procédural, jamais une image statique.
class FunetChatThemeBackground extends StatefulWidget {
  const FunetChatThemeBackground({
    super.key,
    required this.themeId,
    this.pulse = 0,
    this.child,
  });

  final FunetChatThemeId themeId;
  final double pulse;
  final Widget? child;

  @override
  State<FunetChatThemeBackground> createState() =>
      _FunetChatThemeBackgroundState();
}

class _FunetChatThemeBackgroundState extends State<FunetChatThemeBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  Duration get _cycle => widget.themeId == FunetChatThemeId.premiumAbstract
      ? const Duration(seconds: 10)
      : const Duration(seconds: 28);

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: _cycle,
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant FunetChatThemeBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.themeId != widget.themeId) {
      _c.duration = _cycle;
      if (!FunetMotion.reduce(context) && !_c.isAnimating) {
        _c.repeat();
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (FunetMotion.reduce(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    final softFx = !reduce && !kIsWeb;

    return ListenableBuilder(
      listenable: FunetChatThemeStore.instance,
      builder: (context, _) {
        final theme = FunetChatTheme.byId(widget.themeId);
        final store = FunetChatThemeStore.instance;
        final prevId = store.previousId;
        final transitionT = store.transitionT;

        Widget paintTheme(FunetChatThemeId id, double opacity) {
          return Opacity(
            opacity: opacity,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                if (!reduce) {
                  store.tickAmbient(0.012);
                }
                final t = reduce ? 0.15 : _c.value;
                return CustomPaint(
                  painter: _painterFor(
                    id,
                    t: t,
                    pulse: widget.pulse,
                    reduce: !softFx,
                  ),
                  child: const SizedBox.expand(),
                );
              },
            ),
          );
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            if (prevId != null && transitionT < 1)
              paintTheme(
                prevId,
                1 - Curves.easeOutCubic.transform(transitionT),
              ),
            paintTheme(
              widget.themeId,
              prevId != null && transitionT < 1
                  ? Curves.easeOutCubic.transform(transitionT)
                  : 1,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: theme.isDark
                      ? [
                          Colors.black.withOpacity(0.12),
                          Colors.transparent,
                          Colors.black.withOpacity(0.18),
                        ]
                      : [
                          Colors.white.withOpacity(0.08),
                          Colors.transparent,
                          Colors.white.withOpacity(0.12),
                        ],
                ),
              ),
            ),
            if (widget.child != null) widget.child!,
          ],
        );
      },
    );
  }

  CustomPainter _painterFor(
    FunetChatThemeId id, {
    required double t,
    required double pulse,
    required bool reduce,
  }) {
    return switch (id) {
      FunetChatThemeId.premiumAbstract =>
        _PremiumAbstractPainter(t: t, pulse: pulse, reduce: reduce),
      FunetChatThemeId.abyssFlow =>
        _AbyssFlowPainter(t: t, pulse: pulse, reduce: reduce),
      FunetChatThemeId.silkAurora =>
        _SilkAuroraPainter(t: t, pulse: pulse, reduce: reduce),
      FunetChatThemeId.glassMist =>
        _GlassMistPainter(t: t, pulse: pulse, reduce: reduce),
      FunetChatThemeId.cyanEther =>
        _CyanEtherPainter(t: t, pulse: pulse, reduce: reduce),
      FunetChatThemeId.champagneSilk =>
        _ChampagneSilkPainter(t: t, pulse: pulse, reduce: reduce),
    };
  }
}

// ─── Shared helpers ─────────────────────────────────────────────────────────

Path _ribbon({
  required Size size,
  required double yBase,
  required double amp,
  required double phase,
  required double thickness,
  required double freq,
}) {
  final path = Path();
  final w = size.width;
  final h = size.height;
  path.moveTo(-40, yBase * h);
  for (var x = -40.0; x <= w + 40; x += 12) {
    final nx = x / w;
    final y = yBase * h +
        math.sin(nx * math.pi * freq + phase) * amp * h +
        math.sin(nx * math.pi * (freq * 0.45) + phase * 1.7) * amp * 0.35 * h;
    path.lineTo(x, y);
  }
  for (var x = w + 40; x >= -40; x -= 12) {
    final nx = x / w;
    final y = yBase * h +
        thickness * h +
        math.sin(nx * math.pi * freq + phase + 0.4) * amp * 0.85 * h;
    path.lineTo(x, y);
  }
  path.close();
  return path;
}

void _softGlow(
  Canvas canvas,
  Offset c,
  double r,
  Color color,
) {
  final paint = Paint()
    ..shader = ui.Gradient.radial(
      c,
      r,
      [color, color.withOpacity(0)],
    );
  canvas.drawCircle(c, r, paint);
}

// ─── 0. Premium Abstract (vagues lavande / verre) ───────────────────────────

class _PremiumAbstractPainter extends CustomPainter {
  _PremiumAbstractPainter({
    required this.t,
    required this.pulse,
    required this.reduce,
  });

  final double t;
  final double pulse;
  final bool reduce;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final phase = t * 2 * math.pi;
    final ampBoost = 1 + pulse * 0.12;

    // Fond gris / bleuté subtil.
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFE5E7EB),
          Color(0xFFD1D5DB),
          Color(0xFFE2E8F0),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    _drawFluidWave(
      canvas: canvas,
      size: size,
      phase: phase,
      amplitude: 45 * ampBoost,
      yOffset: size.height * 0.55,
      colors: [
        const Color(0xFFC084FC).withOpacity(0.25),
        const Color(0xFF818CF8).withOpacity(0.15),
        Colors.transparent,
      ],
      reduce: reduce,
    );

    _drawFluidWave(
      canvas: canvas,
      size: size,
      phase: phase + math.pi / 2,
      amplitude: 60 * ampBoost,
      yOffset: size.height * 0.40,
      colors: [
        const Color(0xFF93C5FD).withOpacity(0.30),
        const Color(0xFFDDD6FE).withOpacity(0.10),
        Colors.transparent,
      ],
      reduce: reduce,
    );

    if (!reduce) {
      _drawGlowLine(
        canvas: canvas,
        size: size,
        phase: phase,
        yOffset: size.height * 0.48,
      );
    }
  }

  void _drawFluidWave({
    required Canvas canvas,
    required Size size,
    required double phase,
    required double amplitude,
    required double yOffset,
    required List<Color> colors,
    required bool reduce,
  }) {
    final path = Path();
    path.moveTo(0, size.height);
    path.lineTo(0, yOffset);

    final step = reduce ? 8.0 : 3.0;
    for (double x = 0; x <= size.width; x += step) {
      final y = yOffset +
          math.sin((x / size.width) * 1.5 * math.pi + phase) * amplitude +
          math.cos((x / size.width) * 0.5 * math.pi - phase) *
              (amplitude * 0.5);
      path.lineTo(x, y);
    }
    path.lineTo(size.width, size.height);
    path.close();

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
      ).createShader(Offset.zero & size);

    canvas.drawPath(path, paint);
  }

  void _drawGlowLine({
    required Canvas canvas,
    required Size size,
    required double phase,
    required double yOffset,
  }) {
    final path = Path();
    for (double x = 0; x <= size.width; x += 3) {
      final y = yOffset +
          math.sin((x / size.width) * 1.2 * math.pi + phase) * 35;
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.white.withOpacity(0.0),
          Colors.white.withOpacity(0.55),
          Colors.white.withOpacity(0.1),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _PremiumAbstractPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.pulse != pulse ||
        oldDelegate.reduce != reduce;
  }
}

// ─── 1. Abyss Flow ──────────────────────────────────────────────────────────

class _AbyssFlowPainter extends CustomPainter {
  _AbyssFlowPainter({
    required this.t,
    required this.pulse,
    required this.reduce,
  });

  final double t;
  final double pulse;
  final bool reduce;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = t * math.pi * 2;
    final pulseAmp = 1 + pulse * 0.08;

    // Fond abyssal.
    final bg = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, size.height),
        const [
          Color(0xFF03050F),
          Color(0xFF0A0E28),
          Color(0xFF12081F),
          Color(0xFF05060E),
        ],
        const [0.0, 0.35, 0.7, 1.0],
      );
    canvas.drawRect(Offset.zero & size, bg);

    final layers = <(double, double, double, double, List<Color>)>[
      (0.18, 0.10 * pulseAmp, 1.6, 0.22, [
        const Color(0x661A1A6E),
        const Color(0x445B2C9D),
        const Color(0x00050818),
      ]),
      (0.42, 0.12 * pulseAmp, 2.1, 0.20, [
        const Color(0x775B2C9D),
        const Color(0x55C44B9A),
        const Color(0x001A1A6E),
      ]),
      (0.62, 0.09 * pulseAmp, 1.8, 0.16, [
        const Color(0x6600A3FF),
        const Color(0x448B6CFF),
        const Color(0x00050818),
      ]),
      (0.78, 0.07 * pulseAmp, 2.4, 0.14, [
        const Color(0x55C44B9A),
        const Color(0x338B6CFF),
        const Color(0x00000000),
      ]),
    ];

    for (var i = 0; i < layers.length; i++) {
      final (y, amp, freq, thick, colors) = layers[i];
      final p = phase * (0.55 + i * 0.12) + i * 0.9;
      final path = _ribbon(
        size: size,
        yBase: y,
        amp: amp,
        phase: p,
        thickness: thick,
        freq: freq,
      );
      final paint = Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, y * size.height - amp * size.height),
          Offset(0, (y + thick) * size.height + amp * size.height),
          colors,
        )
        ..maskFilter = reduce
            ? null
            : const MaskFilter.blur(BlurStyle.normal, 18);
      canvas.drawPath(path, paint);
    }

    if (!reduce) {
      _softGlow(
        canvas,
        Offset(size.width * 0.55, size.height * (0.48 + 0.02 * math.sin(phase))),
        size.width * 0.45,
        const Color(0x338B6CFF),
      );
      _softGlow(
        canvas,
        Offset(size.width * 0.3, size.height * 0.7),
        size.width * 0.35,
        const Color(0x22C44B9A),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AbyssFlowPainter old) =>
      old.t != t || old.pulse != pulse || old.reduce != reduce;
}

// ─── 2. Silk Aurora ─────────────────────────────────────────────────────────

class _SilkAuroraPainter extends CustomPainter {
  _SilkAuroraPainter({
    required this.t,
    required this.pulse,
    required this.reduce,
  });

  final double t;
  final double pulse;
  final bool reduce;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = t * math.pi * 2;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(size.width, size.height),
          const [
            Color(0xFFF8F4FC),
            Color(0xFFE8E0F4),
            Color(0xFFD8CCE8),
            Color(0xFFF0EAF8),
          ],
        ),
    );

    for (var i = 0; i < 5; i++) {
      final y = 0.15 + i * 0.16;
      final path = _ribbon(
        size: size,
        yBase: y,
        amp: (0.04 + i * 0.008) * (1 + pulse * 0.06),
        phase: phase * (0.4 + i * 0.08) + i,
        thickness: 0.12,
        freq: 1.4 + i * 0.15,
      );
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, y * size.height),
            Offset(size.width, (y + 0.2) * size.height),
            [
              Color.lerp(const Color(0x88FFFFFF), const Color(0x66B8A0D8), i / 5)!,
              Color.lerp(const Color(0x55D0C0E8), const Color(0x44FFFFFF), i / 5)!,
              const Color(0x00FFFFFF),
            ],
          )
          ..maskFilter = reduce
              ? null
              : const MaskFilter.blur(BlurStyle.normal, 22),
      );
    }

    if (!reduce) {
      _softGlow(
        canvas,
        Offset(size.width * 0.7, size.height * 0.25),
        size.width * 0.4,
        const Color(0x33FFFFFF),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SilkAuroraPainter old) =>
      old.t != t || old.pulse != pulse || old.reduce != reduce;
}

// ─── 3. Glass Mist ──────────────────────────────────────────────────────────

class _GlassMistPainter extends CustomPainter {
  _GlassMistPainter({
    required this.t,
    required this.pulse,
    required this.reduce,
  });

  final double t;
  final double pulse;
  final bool reduce;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = t * math.pi * 2;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [
            Color(0xFFECEFF5),
            Color(0xFFD4DAE6),
            Color(0xFFC0C8D8),
            Color(0xFFE4E8F0),
          ],
        ),
    );

    // Plans verre (parallax lent).
    final planes = [
      (0.08, 0.22, 0.55, 0.28),
      (0.35, 0.40, 0.70, 0.32),
      (0.12, 0.58, 0.48, 0.26),
      (0.42, 0.72, 0.75, 0.22),
    ];
    for (var i = 0; i < planes.length; i++) {
      final (lx, ly, w, h) = planes[i];
      final dx = math.sin(phase * (0.5 + i * 0.1) + i) * 0.03 * (1 + pulse);
      final dy = math.cos(phase * (0.35 + i * 0.08) + i) * 0.02;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          (lx + dx) * size.width,
          (ly + dy) * size.height,
          w * size.width,
          h * size.height,
        ),
        const Radius.circular(28),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = Color.lerp(
            const Color(0x55FFFFFF),
            const Color(0x338090B0),
            i / planes.length,
          )!
          ..maskFilter = reduce
              ? null
              : const MaskFilter.blur(BlurStyle.normal, 12),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0x33FFFFFF),
      );
    }

    // Vague brume douce.
    final mist = _ribbon(
      size: size,
      yBase: 0.45,
      amp: 0.06,
      phase: phase * 0.6,
      thickness: 0.18,
      freq: 1.3,
    );
    canvas.drawPath(
      mist,
      Paint()
        ..color = const Color(0x44A8B0C8)
        ..maskFilter = reduce
            ? null
            : const MaskFilter.blur(BlurStyle.normal, 28),
    );
  }

  @override
  bool shouldRepaint(covariant _GlassMistPainter old) =>
      old.t != t || old.pulse != pulse || old.reduce != reduce;
}

// ─── 4. Cyan Ether ──────────────────────────────────────────────────────────

class _CyanEtherPainter extends CustomPainter {
  _CyanEtherPainter({
    required this.t,
    required this.pulse,
    required this.reduce,
  });

  final double t;
  final double pulse;
  final bool reduce;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = t * math.pi * 2;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [
            Color(0xFFF7FBFE),
            Color(0xFFE8F4FA),
            Color(0xFFD0EAF5),
            Color(0xFFF2F8FC),
          ],
        ),
    );

    for (var i = 0; i < 6; i++) {
      final y = 0.28 + i * 0.07;
      final path = _ribbon(
        size: size,
        yBase: y,
        amp: (0.035 + (i % 3) * 0.01) * (1 + pulse * 0.05),
        phase: phase * (0.7 + i * 0.05) - i * 0.5,
        thickness: 0.05 + (i % 2) * 0.02,
        freq: 2.0 + i * 0.2,
      );
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(size.width, 0),
            [
              const Color(0x00FFFFFF),
              Color.lerp(const Color(0x8860C8E8), const Color(0xAAFFFFFF), i / 6)!,
              Color.lerp(const Color(0x663AAAD0), const Color(0x88B8E8F8), i / 6)!,
              const Color(0x00FFFFFF),
            ],
            const [0.0, 0.35, 0.65, 1.0],
          )
          ..maskFilter = reduce
              ? null
              : MaskFilter.blur(BlurStyle.normal, 10.0 + i.toDouble()),
      );
    }

    if (!reduce) {
      _softGlow(
        canvas,
        Offset(size.width * 0.5, size.height * 0.48),
        size.width * 0.5,
        const Color(0x3360C8E8),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CyanEtherPainter old) =>
      old.t != t || old.pulse != pulse || old.reduce != reduce;
}

// ─── 5. Champagne Silk ──────────────────────────────────────────────────────

class _ChampagneSilkPainter extends CustomPainter {
  _ChampagneSilkPainter({
    required this.t,
    required this.pulse,
    required this.reduce,
  });

  final double t;
  final double pulse;
  final bool reduce;

  @override
  void paint(Canvas canvas, Size size) {
    final phase = t * math.pi * 2;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(size.width * 0.2, size.height),
          const [
            Color(0xFFFFFBF5),
            Color(0xFFF5EDE0),
            Color(0xFFE8DCC8),
            Color(0xFFFAF4EA),
          ],
        ),
    );

    // Plis verticaux soyeux.
    for (var i = 0; i < 7; i++) {
      final xBase = 0.08 + i * 0.13;
      final sway = math.sin(phase * 0.5 + i * 0.7) * 0.025 * (1 + pulse * 0.1);
      final path = Path();
      path.moveTo((xBase + sway) * size.width, -20);
      for (var y = 0.0; y <= size.height + 20; y += 16) {
        final ny = y / size.height;
        final x = (xBase +
                sway * math.cos(ny * math.pi) +
                math.sin(ny * math.pi * 1.5 + phase + i) * 0.02) *
            size.width;
        path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 28 + (i % 3) * 10
          ..strokeCap = StrokeCap.round
          ..color = Color.lerp(
            const Color(0x33FFFFFF),
            const Color(0x44C4A878),
            (i % 4) / 4,
          )!
          ..maskFilter = reduce
              ? null
              : const MaskFilter.blur(BlurStyle.normal, 16),
      );
    }

    if (!reduce) {
      _softGlow(
        canvas,
        Offset(size.width * 0.65, size.height * 0.3),
        size.width * 0.35,
        const Color(0x28C4A878),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ChampagneSilkPainter old) =>
      old.t != t || old.pulse != pulse || old.reduce != reduce;
}
