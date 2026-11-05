import 'package:flutter/material.dart';
import 'package:funet/core/branding/funet_official_signature.dart';
import 'package:funet/core/download/funet_signature_creator_font.dart';
import 'package:funet/core/download/funet_signature_overlay_layout.dart';

/// Dessine le nom du créateur sous la signature officielle (bas-droite).
///
/// Contraste robuste (scrim + halo) sans redessiner le logo FUNET.
abstract final class FunetSignatureCreatorText {
  FunetSignatureCreatorText._();

  static Future<void> paint({
    required Canvas canvas,
    required FunetSignatureOverlayGeometry geo,
    required String creatorName,
    required double opacity,
  }) async {
    final name = creatorName.trim();
    if (name.isEmpty || opacity <= 0) return;

    await FunetSignatureCreatorFont.ensureLoaded();

    final a = opacity.clamp(0.0, 1.0);
    final fontSize = geo.creatorFontSize;
    final maxWidth = (geo.signatureRect.width * 1.15)
        .clamp(fontSize * 4, geo.videoSize.width - geo.margin * 2);

    final style = TextStyle(
      fontFamily: FunetSignatureCreatorFont.isLoaded &&
              FunetSignatureCreatorFont.resolvedPath != null
          ? FunetSignatureCreatorFont.family
          : null,
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      letterSpacing: (fontSize * 0.04).clamp(0.2, 1.2),
      height: 1.05,
      color: Colors.white.withValues(alpha: 0.96 * a),
    );

    final tp = TextPainter(
      text: TextSpan(text: name, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);

    if (tp.width <= 0 || tp.height <= 0) return;

    final padX = (fontSize * 0.35).clamp(3.0, 10.0);
    final padY = (fontSize * 0.22).clamp(2.0, 7.0);
    final nameX = (geo.signatureRect.right - tp.width)
        .clamp(geo.margin, geo.videoSize.width - geo.margin - tp.width);
    final nameY = geo.signatureRect.bottom + geo.creatorGap;
    // Garde le texte dans le cadre image.
    final safeY = nameY.clamp(
      0.0,
      geo.videoSize.height - geo.margin - tp.height - padY,
    );

    final bg = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        nameX - padX,
        safeY - padY * 0.35,
        tp.width + padX * 2,
        tp.height + padY * 1.15,
      ),
      Radius.circular((fontSize * 0.28).clamp(2.0, 8.0)),
    );

    // Scrim discret pour lisibilité sur fond clair / détaillé.
    canvas.drawRRect(
      bg,
      Paint()..color = const Color(0xE60C2E38).withValues(alpha: 0.72 * a),
    );
    // Liseré cyan très léger (aligné tokens officiels).
    canvas.drawRRect(
      bg,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = (fontSize * 0.06).clamp(0.6, 1.4)
        ..color = FunetOfficialSignatureTokens.cyanGlow
            .withValues(alpha: 0.35 * a),
    );

    // Halo sombre sous le glyphe (lisibilité sans masquer le sujet).
    final shadow = TextPainter(
      text: TextSpan(
        text: name,
        style: style.copyWith(
          color: Colors.black.withValues(alpha: 0.55 * a),
          shadows: [
            Shadow(
              color: Colors.black.withValues(alpha: 0.45 * a),
              blurRadius: fontSize * 0.35,
              offset: Offset(0, fontSize * 0.06),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    shadow.paint(canvas, Offset(nameX, safeY));

    tp.paint(canvas, Offset(nameX, safeY));
  }

  /// Zone approximative du nom (tests pixels).
  static Rect nameBounds({
    required FunetSignatureOverlayGeometry geo,
    required double textWidth,
    required double textHeight,
  }) {
    final padX = (geo.creatorFontSize * 0.35).clamp(3.0, 10.0);
    final padY = (geo.creatorFontSize * 0.22).clamp(2.0, 7.0);
    final nameX = (geo.signatureRect.right - textWidth)
        .clamp(geo.margin, geo.videoSize.width - geo.margin - textWidth);
    final nameY = geo.signatureRect.bottom + geo.creatorGap;
    return Rect.fromLTWH(
      nameX - padX,
      nameY - padY * 0.35,
      textWidth + padX * 2,
      textHeight + padY * 1.15,
    );
  }
}
