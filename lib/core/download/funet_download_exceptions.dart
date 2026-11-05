/// Erreurs du pipeline de téléchargement signé FUNET (photo / vidéo).
sealed class FunetDownloadException implements Exception {
  const FunetDownloadException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class FunetDownloadRestrictedException extends FunetDownloadException {
  const FunetDownloadRestrictedException(super.message);
}

class FunetDownloadNotVideoException extends FunetDownloadException {
  const FunetDownloadNotVideoException(super.message);
}

class FunetDownloadNotImageException extends FunetDownloadException {
  const FunetDownloadNotImageException(super.message);
}

class FunetDownloadUnsupportedMediaException extends FunetDownloadException {
  const FunetDownloadUnsupportedMediaException(super.message);
}

class FunetDownloadFetchException extends FunetDownloadException {
  const FunetDownloadFetchException(super.message);
}

class FunetSignedVideoEncoderUnavailableException
    extends FunetDownloadException {
  const FunetSignedVideoEncoderUnavailableException(super.message);
}

class FunetSignedVideoEncodeException extends FunetDownloadException {
  const FunetSignedVideoEncodeException(super.message);
}

class FunetSignedImageDecodeException extends FunetDownloadException {
  const FunetSignedImageDecodeException(super.message);
}

class FunetSignedImageEncodeException extends FunetDownloadException {
  const FunetSignedImageEncodeException(super.message);
}

class FunetDownloadSaveException extends FunetDownloadException {
  const FunetDownloadSaveException(super.message);
}
