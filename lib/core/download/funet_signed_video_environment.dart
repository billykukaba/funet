import 'package:flutter/foundation.dart';
import 'package:funet/core/download/funet_signed_video_composer.dart';
import 'package:funet/core/download/funet_signed_video_composer_resolve.dart';
import 'package:funet/core/download/funet_signed_video_environment_probe.dart';

/// Diagnostic d’environnement pour l’export vidéo signé (pas un mock).
class FunetSignedVideoEnvironmentReport {
  const FunetSignedVideoEnvironmentReport({
    required this.encoderAvailable,
    required this.encoderLabel,
    required this.canProduceGalleryMp4,
    required this.canProduceLocalMp4,
    required this.blockers,
    this.ffmpegVersionLine,
  });

  final bool encoderAvailable;
  final String encoderLabel;

  /// Galerie Android MediaStore — uniquement si implémenté + testé.
  final bool canProduceGalleryMp4;

  /// Fichier MP4 local (Downloads desktop / temp) si encodeur OK.
  final bool canProduceLocalMp4;

  final List<String> blockers;
  final String? ffmpegVersionLine;
}

abstract final class FunetSignedVideoEnvironment {
  FunetSignedVideoEnvironment._();

  /// Sonde réelle de l’encodeur et des capacités de sauvegarde.
  static Future<FunetSignedVideoEnvironmentReport> probe({
    FunetSignedVideoComposer? composer,
  }) async {
    final ffmpeg = await probeFfmpegAvailability();
    final resolved = composer ?? await resolveDefaultSignedVideoComposer();
    final available = await resolved.isAvailable;
    final label = resolved.runtimeType.toString();

    final blockers = <String>[];

    if (!available) {
      blockers.add(
        'Encodeur indisponible: ffmpeg n’est pas sur le PATH '
        'et aucun encodeur natif Android/iOS n’est branché.',
      );
    }

    if (kIsWeb) {
      blockers.add(
        'Web: pas d’encodeur ffmpeg embarqué; MediaRecorder canvas non branché.',
      );
    }

    blockers.add(
      'Galerie Android (MediaStore / READ+WRITE media) non implémentée: '
      'aucune dépendance gal/saver; un chemin cache ≠ galerie.',
    );

    if (!available) {
      blockers.add(
        'Obstacle immédiat: installer ffmpeg (desktop) OU autoriser '
        'l’ajout d’un encodeur mobile (watermark_kit BSD / ffmpeg_kit LGPL-GPL) '
        'puis retester un vrai MP4.',
      );
    }

    return FunetSignedVideoEnvironmentReport(
      encoderAvailable: available,
      encoderLabel: label,
      canProduceGalleryMp4: false,
      canProduceLocalMp4: available && !kIsWeb,
      blockers: blockers,
      ffmpegVersionLine: ffmpeg.versionLine,
    );
  }
}
