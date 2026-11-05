import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:funet/core/branding/funet_official_signature.dart';
import 'package:funet/core/download/funet_signature_animation_timeline.dart';
import 'package:funet/core/download/funet_signature_creator_font.dart';
import 'package:funet/core/download/funet_signature_creator_text.dart';
import 'package:funet/core/download/funet_signature_overlay_layout.dart';

/// Rend une frame transparente (PNG) de la signature officielle + créateur.
///
/// Utilise les painters du composant officiel — pas une image de remplacement.
class FunetSignatureFrameRenderer {
  const FunetSignatureFrameRenderer();

  /// Frame à [drawProgress] (0→1) dans un canvas de [videoSize].
  Future<Uint8List> renderPngFrame({
    required Size videoSize,
    required double drawProgress,
    String? creatorName,
    bool showGlow = true,
  }) async {
    await FunetSignatureCreatorFont.ensureLoaded();

    final geo = FunetSignatureOverlayLayout.forVideoSize(videoSize);
    final w = videoSize.width.round().clamp(2, 8192);
    final h = videoSize.height.round().clamp(2, 8192);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()));

    final progress = drawProgress.clamp(0.0, 1.0);
    final lettersT = progress >= 1
        ? 1.0
        : _mapLetters(progress);
    final wifiT = progress >= 1 ? 1.0 : _mapWifi(progress);
    final finishT = progress >= 1 ? 1.0 : _mapFinish(progress);
    final sparkT = progress >= 1 ? 1.0 : (progress / 0.10).clamp(0.0, 1.0);

    final sig = geo.signatureRect;
    canvas.save();
    canvas.translate(sig.left, sig.top);

    final wordW = FunetWordmarkGeometry.intrinsicWidthFor(sig.height);
    final wifiH = sig.height * 0.90;
    final wifiW = wifiH * 0.76;
    final gap = (sig.height * 0.055).clamp(1.5, 8.0);
    final scale = sig.width / (wordW + gap + wifiW);

    canvas.scale(scale);

    final wordPainter = FunetWordmarkDrawPainter(
      progress: lettersT,
      spark: sparkT,
      finish: finishT,
      glowOn: showGlow,
      glowFactor: showGlow ? 0.85 : 0,
      showTip: progress > 0.001 && progress < 0.985,
      blue: FunetOfficialSignatureTokens.wordmarkColor,
      cyan: FunetOfficialSignatureTokens.cyanGlow,
      accent: FunetOfficialSignatureTokens.accentSoft,
    );
    wordPainter.paint(canvas, Size(wordW, sig.height / scale));

    canvas.translate(wordW + gap, sig.height * 0.01 / scale);
    FunetWifiMarkPainter(
      color: FunetOfficialSignatureTokens.wifiColor,
      progress: wifiT,
      glowOn: showGlow,
      strokeWidth: (1.85 + (sig.height / 60)).clamp(1.45, 2.85),
      glowColor: FunetOfficialSignatureTokens.cyanGlow,
      glowFactor: showGlow ? 0.75 : 0,
    ).paint(canvas, Size(wifiW, wifiH / scale));

    canvas.restore();

    final name = creatorName?.trim();
    if (name != null && name.isNotEmpty && progress > 0.55) {
      final nameOpacity = ((progress - 0.55) / 0.25).clamp(0.0, 1.0);
      await FunetSignatureCreatorText.paint(
        canvas: canvas,
        geo: geo,
        creatorName: name,
        opacity: nameOpacity,
      );
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(w, h);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (bytes == null) {
      throw StateError('Impossible d’encoder la frame PNG de signature.');
    }
    return bytes.buffer.asUint8List();
  }

  /// Séquence de frames PNG pour le dessin + une frame de maintien.
  Future<List<Uint8List>> renderDrawSequence({
    required Size videoSize,
    String? creatorName,
    bool showGlow = true,
    int fps = 24,
  }) async {
    final count = FunetSignatureAnimationTimeline.drawFrameCount(fps: fps);
    final frames = <Uint8List>[];
    for (var i = 0; i <= count; i++) {
      final elapsed = FunetSignatureAnimationTimeline.elapsedForDrawFrame(
        i,
        fps: fps,
      );
      final p = FunetSignatureAnimationTimeline.drawProgressAt(elapsed);
      frames.add(
        await renderPngFrame(
          videoSize: videoSize,
          drawProgress: p,
          creatorName: creatorName,
          showGlow: showGlow,
        ),
      );
    }
    // Frame de maintien explicite (état final).
    if (frames.isEmpty ||
        FunetSignatureAnimationTimeline.drawProgressAt(
              FunetSignatureAnimationTimeline.elapsedForDrawFrame(
                count,
                fps: fps,
              ),
            ) <
            1) {
      frames.add(
        await renderPngFrame(
          videoSize: videoSize,
          drawProgress: 1,
          creatorName: creatorName,
          showGlow: showGlow,
        ),
      );
    }
    return frames;
  }

  // Intervalles alignés sur FunetOfficialSignatureState.
  static double _mapLetters(double t) =>
      _interval(t, 0.04, 0.58, Curves.linear);
  static double _mapWifi(double t) =>
      _interval(t, 0.62, 0.86, Curves.easeOutCubic);
  static double _mapFinish(double t) =>
      _interval(t, 0.52, 0.70, Curves.easeInOutCubic);

  static double _interval(
    double t,
    double start,
    double end,
    Curve curve,
  ) {
    if (t <= start) return 0;
    if (t >= end) return 1;
    final raw = (t - start) / (end - start);
    return curve.transform(raw.clamp(0.0, 1.0));
  }
}
