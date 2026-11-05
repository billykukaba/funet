import 'package:funet/core/download/funet_ffmpeg_probe_io.dart';

/// Sonde ffmpeg réelle (desktop / mobile IO).
Future<({bool available, String? versionLine})> probeFfmpegAvailability() {
  return probeFfmpegCli();
}
