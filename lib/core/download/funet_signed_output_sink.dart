import 'package:funet/core/download/funet_signed_output_sink_impl.dart';
import 'package:funet/core/download/funet_signed_video_request.dart';

/// Nature réelle de la persistance (honnêteté produit).
enum FunetSignedSaveKind {
  /// Déclenchement du téléchargement navigateur (Web).
  browserDownload,

  /// Dossier Téléchargements utilisateur (desktop typique).
  userDownloadsFolder,

  /// Cache / temp applicatif — **pas** la galerie Android.
  temporaryCache,

  /// Aucune persistance.
  none,
}

class FunetSignedSaveResult {
  const FunetSignedSaveResult({
    required this.kind,
    this.path,
  });

  final FunetSignedSaveKind kind;

  /// Chemin local si applicable ; null sur Web (blob download).
  final String? path;
}

typedef FunetSignedOutputSinkWithResult = Future<FunetSignedSaveResult> Function(
  FunetSignedVideoComposition composition, {
  required String suggestedFileName,
});

/// Sink par défaut plateforme (Web download / fichier local).
///
/// **Ne prétend jamais** écrire dans la galerie Android.
FunetSignedOutputSinkWithResult createDefaultSignedOutputSink() {
  return persistSignedVideoComposition;
}
