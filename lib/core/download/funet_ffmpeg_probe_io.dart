import 'dart:io';

/// Sonde CLI ffmpeg (IO uniquement).
Future<({bool available, String? versionLine})> probeFfmpegCli() async {
  try {
    final result = await Process.run('ffmpeg', ['-version']);
    if (result.exitCode != 0) {
      return (available: false, versionLine: null);
    }
    final out = (result.stdout as String?) ?? '';
    final line = out.split('\n').firstWhere(
          (l) => l.trim().isNotEmpty,
          orElse: () => 'ffmpeg (version inconnue)',
        );
    return (available: true, versionLine: line.trim());
  } catch (_) {
    return (available: false, versionLine: null);
  }
}
