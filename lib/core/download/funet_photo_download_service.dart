import 'dart:typed_data';

import 'package:funet/core/download/funet_creator_attribution.dart';
import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_download_policy.dart';
import 'package:funet/core/download/funet_media_kind.dart';
import 'package:funet/core/download/funet_media_source_fetcher.dart';
import 'package:funet/core/download/funet_signed_image_composer.dart';
import 'package:funet/core/download/funet_signed_output_sink.dart';
import 'package:funet/core/download/funet_signed_video_request.dart';
import 'package:funet/core/interactions/funet_content_target.dart';

/// Résultat d’un téléchargement photo signé.
class FunetPhotoDownloadResult {
  const FunetPhotoDownloadResult({
    required this.composition,
    required this.creatorName,
    required this.contentId,
    required this.save,
  });

  final FunetSignedVideoComposition composition;
  final String? creatorName;
  final String contentId;
  final FunetSignedSaveResult save;
}

/// Orchestre politique → fetch copie → composition PNG signée → save.
///
/// Aucun chemin ne renvoie la photo originale non signée.
class FunetPhotoDownloadService {
  FunetPhotoDownloadService({
    FunetMediaSourceFetcher? fetcher,
    FunetSignedImageComposer? composer,
    FunetSignedOutputSinkWithResult? outputSink,
    bool persistByDefault = true,
  })  : _fetcher = fetcher ?? FunetMediaSourceFetcher(),
        _composer = composer ?? FunetSignedImageComposer(),
        _outputSink = outputSink ??
            (persistByDefault ? createDefaultSignedOutputSink() : null),
        _ownsFetcher = fetcher == null;

  final FunetMediaSourceFetcher _fetcher;
  final FunetSignedImageComposer _composer;
  final FunetSignedOutputSinkWithResult? _outputSink;
  final bool _ownsFetcher;

  Future<FunetPhotoDownloadResult>? _inFlight;

  Future<FunetPhotoDownloadResult> downloadSignedPhoto(
    FunetContentTarget target, {
    bool showGlow = true,
    FunetFetchedMediaSource? prefetched,
  }) {
    if (_inFlight != null) {
      return Future.error(
        const FunetDownloadRestrictedException(
          'Un téléchargement signé est déjà en cours.',
        ),
      );
    }
    final future = _run(
      target,
      showGlow: showGlow,
      prefetched: prefetched,
    );
    _inFlight = future;
    return future.whenComplete(() {
      if (identical(_inFlight, future)) _inFlight = null;
    });
  }

  Future<FunetPhotoDownloadResult> _run(
    FunetContentTarget target, {
    required bool showGlow,
    FunetFetchedMediaSource? prefetched,
  }) async {
    FunetDownloadPolicy.assertSignedPhotoAllowed(target);

    final creator = FunetCreatorAttribution.displayCreatorName(target);
    final url = target.mediaUrl!.trim();

    final source = prefetched ?? await _fetcher.fetch(url);
    if (source.kind != FunetMediaKind.image) {
      throw const FunetDownloadNotImageException(
        'Le média source n’est pas une image décodable comme photo.',
      );
    }

    final composition = await _composer.compose(
      sourceBytes: source.bytes,
      creatorName: creator,
      showGlow: showGlow,
      sourceMime: source.mimeType,
    );

    if (composition.outputBytes.isEmpty ||
        composition.mimeType != 'image/png' ||
        composition.fileExtension != 'png') {
      throw const FunetSignedImageEncodeException(
        'Composition photo signée invalide — export annulé.',
      );
    }

    final sink = _outputSink;
    FunetSignedSaveResult save;
    if (sink == null) {
      save = const FunetSignedSaveResult(kind: FunetSignedSaveKind.none);
    } else {
      final base = _safeFileBase(target);
      try {
        save = await sink(
          composition,
          suggestedFileName: '${base}_funet_signed.png',
        );
      } on FunetDownloadException {
        rethrow;
      } catch (e) {
        throw FunetDownloadSaveException('Échec de sauvegarde: $e');
      }
    }

    return FunetPhotoDownloadResult(
      composition: composition,
      creatorName: creator,
      contentId: target.id,
      save: save,
    );
  }

  /// Composition seule (tests / injection d’octets).
  Future<FunetSignedVideoComposition> composeBytes(
    Uint8List sourceBytes, {
    String? creatorName,
    bool showGlow = true,
    String sourceMime = 'image/png',
  }) {
    return _composer.compose(
      sourceBytes: sourceBytes,
      creatorName: creatorName,
      showGlow: showGlow,
      sourceMime: sourceMime,
    );
  }

  String _safeFileBase(FunetContentTarget target) {
    final raw = target.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    if (raw.isEmpty) return 'funet_photo';
    return raw.length > 48 ? raw.substring(0, 48) : raw;
  }

  void dispose() {
    if (_ownsFetcher) _fetcher.close();
  }
}
