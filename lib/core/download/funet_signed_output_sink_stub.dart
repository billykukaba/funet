import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_signed_output_sink.dart';
import 'package:funet/core/download/funet_signed_video_request.dart';

Future<FunetSignedSaveResult> persistSignedVideoComposition(
  FunetSignedVideoComposition composition, {
  required String suggestedFileName,
}) async {
  throw const FunetDownloadSaveException(
    'Persistance du fichier signé indisponible sur cette plateforme.',
  );
}
