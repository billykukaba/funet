// Fichier conditionnel Web uniquement (*_web.dart) — autorisé par la règle
// funet-web-android-parity (pas dans le code partagé).
// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:html' as html;
import 'dart:typed_data';

import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_signed_output_sink.dart';
import 'package:funet/core/download/funet_signed_video_request.dart';

/// Téléchargement navigateur réel (blob + ancre). Pas une galerie.
Future<FunetSignedSaveResult> persistSignedVideoComposition(
  FunetSignedVideoComposition composition, {
  required String suggestedFileName,
}) async {
  if (composition.outputBytes.isEmpty) {
    throw const FunetDownloadSaveException(
      'Fichier signé vide — sauvegarde Web annulée.',
    );
  }

  final bytes = Uint8List.fromList(composition.outputBytes);
  final blob = html.Blob([bytes], composition.mimeType);
  final url = html.Url.createObjectUrlFromBlob(blob);
  try {
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', suggestedFileName)
      ..style.display = 'none';
    html.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
  } catch (e) {
    throw FunetDownloadSaveException(
      'Échec du téléchargement navigateur: $e',
    );
  } finally {
    html.Url.revokeObjectUrl(url);
  }

  return const FunetSignedSaveResult(kind: FunetSignedSaveKind.browserDownload);
}
