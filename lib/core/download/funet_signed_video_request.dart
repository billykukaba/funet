import 'dart:typed_data';
import 'dart:ui';

/// Demande de composition d’une copie vidéo signée.
class FunetSignedVideoRequest {
  const FunetSignedVideoRequest({
    required this.sourceVideoBytes,
    required this.videoSize,
    required this.overlayFramesPng,
    required this.drawDuration,
    required this.fps,
    this.creatorName,
    this.contentId,
    this.sourceMime = 'video/mp4',
  });

  /// Octets de la vidéo source (copie, jamais l’original publication).
  final Uint8List sourceVideoBytes;

  /// Dimensions logiques de composition (si inconnues : estimation).
  final Size videoSize;

  /// Frames PNG transparentes : dessin progressif puis dernière = maintien.
  final List<Uint8List> overlayFramesPng;

  final Duration drawDuration;
  final int fps;
  final String? creatorName;
  final String? contentId;
  final String sourceMime;
}

/// Résultat d’une composition réussie.
class FunetSignedVideoComposition {
  const FunetSignedVideoComposition({
    required this.outputBytes,
    required this.mimeType,
    required this.fileExtension,
    this.width,
    this.height,
    this.notes = const [],
  });

  final Uint8List outputBytes;
  final String mimeType;
  final String fileExtension;
  final int? width;
  final int? height;

  /// Compromis documentés (ex. ré-encodage H.264).
  final List<String> notes;
}
