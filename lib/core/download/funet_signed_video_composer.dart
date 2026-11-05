import 'dart:convert';
import 'dart:typed_data';

import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_signed_video_request.dart';

/// Brûle la signature dans une **copie** vidéo.
///
/// Implémentations :
/// - FFmpeg CLI (IO) si `ffmpeg` est sur le PATH ;
/// - [FunetRecordingSignedVideoComposer] — tests ;
/// - [FunetUnavailableSignedVideoComposer] — défaut.
abstract class FunetSignedVideoComposer {
  const FunetSignedVideoComposer();

  Future<bool> get isAvailable;

  Future<FunetSignedVideoComposition> compose(FunetSignedVideoRequest request);
}

/// Défaut : refuse clairement (pas de faux succès / logo statique silencieux).
class FunetUnavailableSignedVideoComposer extends FunetSignedVideoComposer {
  const FunetUnavailableSignedVideoComposer();

  @override
  Future<bool> get isAvailable async => false;

  @override
  Future<FunetSignedVideoComposition> compose(
    FunetSignedVideoRequest request,
  ) async {
    throw const FunetSignedVideoEncoderUnavailableException(
      'Aucun encodeur vidéo signé disponible sur cette plateforme. '
      'Installez ffmpeg (PATH) pour le bureau, ou branchez un encodeur '
      'natif Android/iOS (ex. watermark_kit / ffmpeg_kit) — voir '
      'lib/core/download/README.md.',
    );
  }
}

/// Composer de test : conteneur vérifiable (pas un MP4 galerie).
class FunetRecordingSignedVideoComposer extends FunetSignedVideoComposer {
  FunetRecordingSignedVideoComposer();

  FunetSignedVideoRequest? lastRequest;

  @override
  Future<bool> get isAvailable async => true;

  @override
  Future<FunetSignedVideoComposition> compose(
    FunetSignedVideoRequest request,
  ) async {
    lastRequest = request;
    if (request.overlayFramesPng.isEmpty) {
      throw const FunetSignedVideoEncodeException(
        'Aucune frame de signature à composer.',
      );
    }
    final meta = <String, Object?>{
      'magic': 'FUNET_SIGNED_VIDEO_PROBE',
      'contentId': request.contentId,
      'creatorName': request.creatorName,
      'fps': request.fps,
      'drawMs': request.drawDuration.inMilliseconds,
      'frameCount': request.overlayFramesPng.length,
      'videoW': request.videoSize.width,
      'videoH': request.videoSize.height,
      'sourceBytes': request.sourceVideoBytes.length,
      'sourceMime': request.sourceMime,
    };
    final payload = utf8.encode(jsonEncode(meta));
    final out = BytesBuilder()
      ..add(utf8.encode('FUNETSIG1'))
      ..add(payload)
      ..add(request.overlayFramesPng.last);
    return FunetSignedVideoComposition(
      outputBytes: out.toBytes(),
      mimeType: 'application/x-funet-signed-probe',
      fileExtension: 'funetsig',
      width: request.videoSize.width.round(),
      height: request.videoSize.height.round(),
      notes: const [
        'Conteneur de preuve pour tests — pas un MP4 lecture galerie.',
      ],
    );
  }
}
