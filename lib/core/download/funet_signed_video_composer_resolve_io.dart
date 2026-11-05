import 'package:funet/core/download/funet_ffmpeg_signed_video_composer.dart';
import 'package:funet/core/download/funet_signed_video_composer.dart';

Future<FunetSignedVideoComposer> resolvePlatformSignedVideoComposer() async {
  const ffmpeg = FunetFfmpegSignedVideoComposer();
  if (await ffmpeg.isAvailable) return ffmpeg;
  return const FunetUnavailableSignedVideoComposer();
}
