import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_media_kind.dart';
import 'package:funet/core/interactions/funet_content_target.dart';

/// Règles de téléchargement signé — ne contourne aucune restriction.
abstract final class FunetDownloadPolicy {
  FunetDownloadPolicy._();

  static const _videoExtensions = {
    '.mp4',
    '.mov',
    '.webm',
    '.m4v',
    '.mkv',
  };

  static const _imageExtensions = {
    '.png',
    '.jpg',
    '.jpeg',
    '.webp',
    '.gif',
    '.bmp',
    '.heic',
    '.heif',
  };

  static const _videoMimeHints = {
    'video/mp4',
    'video/webm',
    'video/quicktime',
    'video/x-m4v',
  };

  static const _imageMimeHints = {
    'image/png',
    'image/jpeg',
    'image/jpg',
    'image/webp',
    'image/gif',
    'image/bmp',
    'image/heic',
    'image/heif',
  };

  /// Restrictions communes (Live / FuText / flag / URL).
  static void assertSignedDownloadBaseAllowed(FunetContentTarget target) {
    if (!target.downloadsEnabled) {
      throw const FunetDownloadRestrictedException(
        'Le téléchargement est désactivé pour cette publication.',
      );
    }
    if (target.kind == FunetContentKind.fuText) {
      throw const FunetDownloadRestrictedException(
        'Les FuText ne sont pas téléchargeables.',
      );
    }
    if (target.kind == FunetContentKind.live) {
      throw const FunetDownloadRestrictedException(
        'Les Lives ne sont pas téléchargeables.',
      );
    }
    final url = target.mediaUrl?.trim() ?? '';
    if (url.isEmpty) {
      throw const FunetDownloadRestrictedException(
        'Aucun média téléchargeable pour ce contenu.',
      );
    }
  }

  /// Vérifie qu’un téléchargement vidéo signé peut démarrer.
  static void assertSignedVideoAllowed(FunetContentTarget target) {
    assertSignedDownloadBaseAllowed(target);
    final url = target.mediaUrl!.trim();
    if (!looksLikeVideoUrl(url) && !target.treatAsVideo) {
      throw const FunetDownloadNotVideoException(
        'La signature FUNET vidéo ne s’applique qu’aux vidéos.',
      );
    }
    if (looksLikeImageUrl(url) && !target.treatAsVideo) {
      throw const FunetDownloadNotVideoException(
        'Ce média est une photo — utilisez le pipeline photo signé.',
      );
    }
  }

  /// Vérifie qu’un téléchargement photo signé peut démarrer (indices URL).
  ///
  /// La classification définitive se fait après fetch (MIME + magic bytes).
  static void assertSignedPhotoAllowed(FunetContentTarget target) {
    assertSignedDownloadBaseAllowed(target);
    final url = target.mediaUrl!.trim();
    if (looksLikeVideoUrl(url) || target.treatAsVideo) {
      if (!looksLikeImageUrl(url)) {
        throw const FunetDownloadNotImageException(
          'Ce média est une vidéo — utilisez le pipeline vidéo signé.',
        );
      }
    }
  }

  /// Indice de routage avant fetch (URL + flags cible).
  static FunetMediaKind hintMediaKind(FunetContentTarget target) {
    final url = target.mediaUrl?.trim() ?? '';
    if (url.isEmpty) return FunetMediaKind.unknown;

    final imageUrl = looksLikeImageUrl(url);
    final videoUrl = looksLikeVideoUrl(url);

    if (target.treatAsVideo && !imageUrl) {
      return FunetMediaKind.video;
    }
    if (imageUrl && !videoUrl) return FunetMediaKind.image;
    if (videoUrl && !imageUrl) return FunetMediaKind.video;
    if (target.kind == FunetContentKind.shortVideo && !imageUrl) {
      return FunetMediaKind.video;
    }
    return FunetMediaKind.unknown;
  }

  /// Classification après récupération (priorité : magic bytes → MIME → URL).
  static FunetMediaKind classifyFetchedMedia({
    required List<int> bytes,
    String? mimeType,
    String? mediaUrl,
  }) {
    if (looksLikeImageBytes(bytes)) return FunetMediaKind.image;
    if (looksLikeVideoBytes(bytes)) return FunetMediaKind.video;

    if (looksLikeImageMime(mimeType)) return FunetMediaKind.image;
    if (looksLikeVideoMime(mimeType)) return FunetMediaKind.video;

    if (mediaUrl != null) {
      if (looksLikeImageUrl(mediaUrl) && !looksLikeVideoUrl(mediaUrl)) {
        return FunetMediaKind.image;
      }
      if (looksLikeVideoUrl(mediaUrl) && !looksLikeImageUrl(mediaUrl)) {
        return FunetMediaKind.video;
      }
    }
    return FunetMediaKind.unknown;
  }

  static bool looksLikeVideoUrl(String url) {
    final lower = url.toLowerCase();
    final path = lower.split('?').first;
    for (final ext in _videoExtensions) {
      if (path.endsWith(ext)) return true;
    }
    return false;
  }

  static bool looksLikeImageUrl(String url) {
    final lower = url.toLowerCase();
    final path = lower.split('?').first;
    for (final ext in _imageExtensions) {
      if (path.endsWith(ext)) return true;
    }
    return false;
  }

  static bool looksLikeVideoMime(String? mime) {
    if (mime == null || mime.isEmpty) return false;
    final m = mime.toLowerCase().split(';').first.trim();
    if (m.startsWith('video/')) return true;
    return _videoMimeHints.contains(m);
  }

  static bool looksLikeImageMime(String? mime) {
    if (mime == null || mime.isEmpty) return false;
    final m = mime.toLowerCase().split(';').first.trim();
    if (m.startsWith('image/')) return true;
    return _imageMimeHints.contains(m);
  }

  /// Sniff basique des magic bytes (MP4 / WebM).
  static bool looksLikeVideoBytes(List<int> bytes) {
    if (bytes.length < 12) return false;
    // WebM / Matroska EBML
    if (bytes[0] == 0x1A &&
        bytes[1] == 0x45 &&
        bytes[2] == 0xDF &&
        bytes[3] == 0xA3) {
      return true;
    }
    // MP4 : "...ftyp" aux octets 4..8
    if (bytes.length >= 8 &&
        bytes[4] == 0x66 &&
        bytes[5] == 0x74 &&
        bytes[6] == 0x79 &&
        bytes[7] == 0x70) {
      return true;
    }
    return false;
  }

  /// Sniff magic bytes image (PNG / JPEG / GIF / WebP / BMP).
  static bool looksLikeImageBytes(List<int> bytes) {
    if (bytes.length < 3) return false;

    // PNG
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47 &&
        bytes[4] == 0x0D &&
        bytes[5] == 0x0A &&
        bytes[6] == 0x1A &&
        bytes[7] == 0x0A) {
      return true;
    }

    // JPEG
    if (bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
      return true;
    }

    // GIF
    if (bytes.length >= 6 &&
        bytes[0] == 0x47 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x38 &&
        (bytes[4] == 0x37 || bytes[4] == 0x39) &&
        bytes[5] == 0x61) {
      return true;
    }

    // BMP
    if (bytes[0] == 0x42 && bytes[1] == 0x4D) {
      return true;
    }

    // WebP : RIFF....WEBP
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return true;
    }

    return false;
  }
}
