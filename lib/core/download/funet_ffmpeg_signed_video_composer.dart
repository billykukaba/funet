import 'dart:io';
import 'dart:typed_data';

import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_ffmpeg_probe_io.dart';
import 'package:funet/core/download/funet_signed_video_composer.dart';
import 'package:funet/core/download/funet_signed_video_request.dart';

/// Composeur vidéo signé via CLI `ffmpeg` (IO uniquement).
///
/// Absent du PATH → [isAvailable] false (pas de faux succès).
class FunetFfmpegSignedVideoComposer extends FunetSignedVideoComposer {
  const FunetFfmpegSignedVideoComposer();

  @override
  Future<bool> get isAvailable async {
    final probe = await probeFfmpegCli();
    return probe.available;
  }

  @override
  Future<FunetSignedVideoComposition> compose(
    FunetSignedVideoRequest request,
  ) async {
    if (!await isAvailable) {
      throw const FunetSignedVideoEncoderUnavailableException(
        'ffmpeg indisponible sur le PATH.',
      );
    }
    if (request.overlayFramesPng.isEmpty) {
      throw const FunetSignedVideoEncodeException(
        'Aucune frame de signature à composer.',
      );
    }
    if (request.sourceVideoBytes.isEmpty) {
      throw const FunetSignedVideoEncodeException(
        'Octets vidéo source vides.',
      );
    }

    final tmp = await Directory.systemTemp.createTemp('funet_signed_vid_');
    try {
      final src = File('${tmp.path}${Platform.pathSeparator}source.bin');
      final overlay = File('${tmp.path}${Platform.pathSeparator}overlay.png');
      final out = File('${tmp.path}${Platform.pathSeparator}out.mp4');

      await src.writeAsBytes(request.sourceVideoBytes, flush: true);
      await overlay.writeAsBytes(request.overlayFramesPng.last, flush: true);

      final w = request.videoSize.width.round().clamp(2, 8192);
      final h = request.videoSize.height.round().clamp(2, 8192);

      // Overlay statique (dernière frame = signature complète) sur la copie.
      final args = <String>[
        '-y',
        '-i',
        src.path,
        '-i',
        overlay.path,
        '-filter_complex',
        '[0:v]scale=$w:$h:force_original_aspect_ratio=decrease,'
            'pad=$w:$h:(ow-iw)/2:(oh-ih)/2[base];'
            '[1:v]scale=$w:$h[ov];'
            '[base][ov]overlay=0:0:format=auto',
        '-c:v',
        'libx264',
        '-pix_fmt',
        'yuv420p',
        '-c:a',
        'copy',
        '-movflags',
        '+faststart',
        out.path,
      ];

      final result = await Process.run('ffmpeg', args);
      if (result.exitCode != 0 || !await out.exists()) {
        final err = (result.stderr as String?)?.trim() ?? 'erreur inconnue';
        throw FunetSignedVideoEncodeException(
          'Échec ffmpeg: $err',
        );
      }

      final bytes = await out.readAsBytes();
      if (bytes.isEmpty) {
        throw const FunetSignedVideoEncodeException(
          'MP4 signé vide après ffmpeg.',
        );
      }

      return FunetSignedVideoComposition(
        outputBytes: Uint8List.fromList(bytes),
        mimeType: 'video/mp4',
        fileExtension: 'mp4',
        width: w,
        height: h,
        notes: const [
          'encoder=ffmpeg-cli',
          'overlay=static-final-signature-frame',
        ],
      );
    } finally {
      try {
        await tmp.delete(recursive: true);
      } catch (_) {}
    }
  }
}
