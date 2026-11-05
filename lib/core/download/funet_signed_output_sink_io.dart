import 'dart:io';

import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_signed_output_sink.dart';
import 'package:funet/core/download/funet_signed_video_request.dart';

/// Persistance fichier locale.
///
/// - Desktop : préfère `%USERPROFILE%/Downloads` ou `$HOME/Downloads`.
/// - Sinon : répertoire temporaire — **jamais** présenté comme galerie Android.
Future<FunetSignedSaveResult> persistSignedVideoComposition(
  FunetSignedVideoComposition composition, {
  required String suggestedFileName,
}) async {
  if (composition.outputBytes.isEmpty) {
    throw const FunetDownloadSaveException(
      'Fichier signé vide — sauvegarde annulée.',
    );
  }

  final safeName = suggestedFileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
  final resolved = await _resolveDirectory();
  final file = File('${resolved.directory.path}${Platform.pathSeparator}$safeName');

  try {
    await resolved.directory.create(recursive: true);
    await file.writeAsBytes(composition.outputBytes, flush: true);
  } on FileSystemException catch (e) {
    throw FunetDownloadSaveException(
      'Échec d’écriture du fichier signé: ${e.message}',
    );
  }

  if (!await file.exists() || await file.length() == 0) {
    throw const FunetDownloadSaveException(
      'Fichier signé absent ou vide après écriture.',
    );
  }

  return FunetSignedSaveResult(kind: resolved.kind, path: file.path);
}

class _ResolvedDir {
  const _ResolvedDir(this.directory, this.kind);
  final Directory directory;
  final FunetSignedSaveKind kind;
}

Future<_ResolvedDir> _resolveDirectory() async {
  final home = Platform.environment['USERPROFILE'] ??
      Platform.environment['HOME'];
  if (home != null && home.isNotEmpty) {
    final downloads = Directory('$home${Platform.pathSeparator}Downloads');
    try {
      if (await downloads.exists()) {
        return _ResolvedDir(downloads, FunetSignedSaveKind.userDownloadsFolder);
      }
    } catch (_) {}
  }

  // Android / fallback : temp — cache, pas MediaStore / galerie.
  final tmp = Directory(
    '${Directory.systemTemp.path}${Platform.pathSeparator}funet_signed_exports',
  );
  return _ResolvedDir(tmp, FunetSignedSaveKind.temporaryCache);
}
