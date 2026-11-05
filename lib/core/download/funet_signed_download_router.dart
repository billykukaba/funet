import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_download_policy.dart';
import 'package:funet/core/download/funet_media_kind.dart';
import 'package:funet/core/download/funet_media_source_fetcher.dart';
import 'package:funet/core/download/funet_photo_download_service.dart';
import 'package:funet/core/download/funet_signed_output_sink.dart';
import 'package:funet/core/download/funet_signed_video_request.dart';
import 'package:funet/core/download/funet_video_download_service.dart';
import 'package:funet/core/interactions/funet_content_target.dart';

/// Résultat unifié photo / vidéo pour l’UI.
class FunetSignedDownloadResult {
  const FunetSignedDownloadResult.photo(this.photo)
      : video = null,
        isPhoto = true;

  const FunetSignedDownloadResult.video(this.video)
      : photo = null,
        isPhoto = false;

  final FunetPhotoDownloadResult? photo;
  final FunetVideoDownloadResult? video;
  final bool isPhoto;

  FunetSignedVideoComposition get composition =>
      isPhoto ? photo!.composition : video!.composition;

  String? get creatorName =>
      isPhoto ? photo!.creatorName : video!.creatorName;

  FunetSignedSaveResult get save =>
      isPhoto ? photo!.save : video!.save;

  String get contentId =>
      isPhoto ? photo!.contentId : video!.contentId;
}

/// Route photo → [FunetPhotoDownloadService], vidéo → [FunetVideoDownloadService].
///
/// Classification : indices URL/flags, puis magic bytes + MIME après fetch
/// lorsque le type n’est pas certain. Aucune branche photo non signée.
class FunetSignedDownloadRouter {
  FunetSignedDownloadRouter({
    FunetMediaSourceFetcher? mediaFetcher,
    FunetPhotoDownloadService? photoService,
    FunetVideoDownloadService? videoService,
    FunetSignedOutputSinkWithResult? outputSink,
    bool persistByDefault = true,
  })  : _mediaFetcher = mediaFetcher ?? FunetMediaSourceFetcher(),
        _ownsMediaFetcher = mediaFetcher == null,
        _photoService = photoService,
        _videoService = videoService,
        _outputSink = outputSink,
        _persistByDefault = persistByDefault;

  final FunetMediaSourceFetcher _mediaFetcher;
  final bool _ownsMediaFetcher;
  final FunetPhotoDownloadService? _photoService;
  final FunetVideoDownloadService? _videoService;
  final FunetSignedOutputSinkWithResult? _outputSink;
  final bool _persistByDefault;

  FunetPhotoDownloadService? _ownedPhoto;
  FunetVideoDownloadService? _ownedVideo;

  FunetPhotoDownloadService get _photo {
    final injected = _photoService;
    if (injected != null) return injected;
    return _ownedPhoto ??= FunetPhotoDownloadService(
      fetcher: _mediaFetcher,
      outputSink: _outputSink,
      persistByDefault: _persistByDefault,
    );
  }

  FunetVideoDownloadService get _video {
    final injected = _videoService;
    if (injected != null) return injected;
    return _ownedVideo ??= FunetVideoDownloadService(
      outputSink: _outputSink,
      persistByDefault: _persistByDefault,
    );
  }

  Future<FunetSignedDownloadResult> downloadSigned(
    FunetContentTarget target,
  ) async {
    FunetDownloadPolicy.assertSignedDownloadBaseAllowed(target);

    final hint = FunetDownloadPolicy.hintMediaKind(target);

    if (hint == FunetMediaKind.video) {
      final result = await _video.downloadSignedVideo(target);
      return FunetSignedDownloadResult.video(result);
    }

    if (hint == FunetMediaKind.image) {
      final result = await _photo.downloadSignedPhoto(target);
      return FunetSignedDownloadResult.photo(result);
    }

    // Ambigu : fetch une fois, classifie, route (photo réutilise les octets).
    final url = target.mediaUrl!.trim();
    final source = await _mediaFetcher.fetch(url);

    switch (source.kind) {
      case FunetMediaKind.image:
        final result = await _photo.downloadSignedPhoto(
          target,
          prefetched: source,
        );
        return FunetSignedDownloadResult.photo(result);
      case FunetMediaKind.video:
        final result = await _video.downloadSignedVideo(target);
        return FunetSignedDownloadResult.video(result);
      case FunetMediaKind.unknown:
        throw const FunetDownloadUnsupportedMediaException(
          'Type de média non reconnu pour le téléchargement signé FUNET.',
        );
    }
  }

  void dispose() {
    _ownedPhoto?.dispose();
    _ownedVideo?.dispose();
    if (_ownsMediaFetcher) {
      _mediaFetcher.close();
    }
  }
}
