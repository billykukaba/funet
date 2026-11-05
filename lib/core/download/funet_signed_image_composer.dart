import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_signature_creator_font.dart';
import 'package:funet/core/download/funet_signature_frame_renderer.dart';
import 'package:funet/core/download/funet_signed_video_request.dart';

/// Compose une **copie** photo avec la signature officielle brûlée (PNG).
///
/// Encodeur : `ImageByteFormat.png` natif Flutter — aucune dépendance tierce.
/// Entrées JPEG / PNG / WebP décodables par le codec Flutter → sortie PNG signée.
///
/// Ne renvoie jamais les octets source en secours.
class FunetSignedImageComposer {
  FunetSignedImageComposer({
    FunetSignatureFrameRenderer renderer = const FunetSignatureFrameRenderer(),
    this.maxLongestSide = 4096,
  }) : _renderer = renderer;

  final FunetSignatureFrameRenderer _renderer;

  /// Limite mémoire : côté le plus long après décodage (proportions conservées).
  final int maxLongestSide;

  Future<FunetSignedVideoComposition> compose({
    required Uint8List sourceBytes,
    String? creatorName,
    bool showGlow = true,
    String sourceMime = 'image/png',
  }) async {
    if (sourceBytes.isEmpty) {
      throw const FunetSignedImageDecodeException(
        'Image source vide — composition annulée.',
      );
    }

    await FunetSignatureCreatorFont.ensureLoaded();

    final decoded = await _decodeImage(sourceBytes);
    try {
      final size = _fitSize(
        Size(decoded.width.toDouble(), decoded.height.toDouble()),
      );
      final w = size.width.round().clamp(2, 8192);
      final h = size.height.round().clamp(2, 8192);

      late final Uint8List overlayPng;
      try {
        overlayPng = await _renderer.renderPngFrame(
          videoSize: Size(w.toDouble(), h.toDouble()),
          drawProgress: 1,
          creatorName: creatorName,
          showGlow: showGlow,
        );
      } catch (e) {
        throw FunetSignedImageEncodeException(
          'Échec du rendu de la signature officielle: $e',
        );
      }

      if (overlayPng.isEmpty || !_isPng(overlayPng)) {
        throw const FunetSignedImageEncodeException(
          'Frame de signature invalide ou vide.',
        );
      }

      final overlay = await _decodeImage(overlayPng);
      try {
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(
          recorder,
          Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
        );

        paintImage(
          canvas: canvas,
          rect: Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
          image: decoded,
          fit: BoxFit.fill,
          filterQuality: FilterQuality.high,
        );

        canvas.drawImageRect(
          overlay,
          Rect.fromLTWH(
            0,
            0,
            overlay.width.toDouble(),
            overlay.height.toDouble(),
          ),
          Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
          Paint(),
        );

        final picture = recorder.endRecording();
        final composed = await picture.toImage(w, h);
        try {
          final byteData =
              await composed.toByteData(format: ui.ImageByteFormat.png);
          if (byteData == null || byteData.lengthInBytes == 0) {
            throw const FunetSignedImageEncodeException(
              'Encodage PNG signé impossible.',
            );
          }

          final out = byteData.buffer.asUint8List();
          if (!_isPng(out) || out.isEmpty) {
            throw const FunetSignedImageEncodeException(
              'Fichier PNG signé invalide ou vide — export annulé.',
            );
          }

          if (_bytesEqual(out, sourceBytes)) {
            throw const FunetSignedImageEncodeException(
              'Le fichier final est identique à la source non signée — export annulé.',
            );
          }

          final notes = <String>[
            'output=image/png (encodeur natif Flutter)',
            'sourceMime=$sourceMime',
            if (decoded.width != w || decoded.height != h)
              'resizedFrom=${decoded.width}x${decoded.height}',
            'exifAndOtherMetadataNotPreserved',
            if (FunetSignatureCreatorFont.resolvedPath != null)
              'creatorFont=${FunetSignatureCreatorFont.resolvedPath}',
          ];

          return FunetSignedVideoComposition(
            outputBytes: out,
            mimeType: 'image/png',
            fileExtension: 'png',
            width: w,
            height: h,
            notes: notes,
          );
        } finally {
          composed.dispose();
        }
      } finally {
        overlay.dispose();
      }
    } finally {
      decoded.dispose();
    }
  }

  Future<ui.Image> _decodeImage(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      try {
        final frame = await codec.getNextFrame();
        return frame.image;
      } finally {
        codec.dispose();
      }
    } catch (e) {
      throw FunetSignedImageDecodeException(
        'Image non décodable: $e',
      );
    }
  }

  Size _fitSize(Size original) {
    final longest =
        original.width > original.height ? original.width : original.height;
    if (longest <= maxLongestSide) return original;
    final scale = maxLongestSide / longest;
    return Size(
      (original.width * scale).roundToDouble().clamp(2, maxLongestSide.toDouble()),
      (original.height * scale).roundToDouble().clamp(2, maxLongestSide.toDouble()),
    );
  }

  static bool _isPng(Uint8List bytes) {
    return bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47;
  }

  static bool _bytesEqual(Uint8List a, Uint8List b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
