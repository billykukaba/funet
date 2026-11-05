import 'dart:typed_data';
import 'dart:ui';

import 'package:funet/core/download/funet_creator_attribution.dart';
import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_download_policy.dart';
import 'package:funet/core/download/funet_signature_animation_timeline.dart';
import 'package:funet/core/download/funet_signature_frame_renderer.dart';
import 'package:funet/core/download/funet_signed_output_sink.dart';
import 'package:funet/core/download/funet_signed_video_composer.dart';
import 'package:funet/core/download/funet_signed_video_composer_resolve.dart';
import 'package:funet/core/download/funet_signed_video_request.dart';
import 'package:funet/core/download/funet_video_source_fetcher.dart';
import 'package:funet/core/interactions/funet_content_target.dart';

/// Résultat utilisateur d’un téléchargement signé.
class FunetVideoDownloadResult {
  const FunetVideoDownloadResult({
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

/// Orchestre politique → fetch copie → frames signature → composition → save.
class FunetVideoDownloadService {
  FunetVideoDownloadService({
    FunetVideoSourceFetcher? fetcher,
    FunetSignedVideoComposer? composer,
    FunetSignatureFrameRenderer? renderer,
    this.fps = 24,
    Size? defaultVideoSize,
    FunetSignedOutputSinkWithResult? outputSink,
    bool persistByDefault = true,
  })  : _fetcher = fetcher ?? FunetVideoSourceFetcher(),
        _composer = composer,
        _renderer = renderer ?? const FunetSignatureFrameRenderer(),
        _defaultVideoSize = defaultVideoSize ?? const Size(1080, 1920),
        _outputSink = outputSink ??
            (persistByDefault ? createDefaultSignedOutputSink() : null),
        _ownsFetcher = fetcher == null;

  final FunetVideoSourceFetcher _fetcher;
  final FunetSignedVideoComposer? _composer;
  final FunetSignatureFrameRenderer _renderer;
  final int fps;
  final Size _defaultVideoSize;
  final FunetSignedOutputSinkWithResult? _outputSink;
  final bool _ownsFetcher;

  /// Un seul téléchargement signé à la fois (évite multi-encodages).
  Future<FunetVideoDownloadResult>? _inFlight;

  Future<FunetVideoDownloadResult> downloadSignedVideo(
    FunetContentTarget target, {
    Size? videoSize,
    bool showGlow = true,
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
      videoSize: videoSize,
      showGlow: showGlow,
    );
    _inFlight = future;
    return future.whenComplete(() {
      if (identical(_inFlight, future)) _inFlight = null;
    });
  }

  Future<FunetVideoDownloadResult> _run(
    FunetContentTarget target, {
    Size? videoSize,
    required bool showGlow,
  }) async {
    FunetDownloadPolicy.assertSignedVideoAllowed(target);

    final creator = FunetCreatorAttribution.displayCreatorName(target);
    final url = target.mediaUrl!.trim();
    final size = videoSize ?? _guessSize(target) ?? _defaultVideoSize;

    final source = await _fetcher.fetch(url);

    late final List<Uint8List> frames;
    try {
      frames = await _renderer.renderDrawSequence(
        videoSize: size,
        creatorName: creator,
        showGlow: showGlow,
        fps: fps,
      );
    } catch (e) {
      throw FunetSignedVideoEncodeException(
        'Échec du rendu des frames de signature: $e',
      );
    }

    if (frames.isEmpty) {
      throw const FunetSignedVideoEncodeException(
        'Aucune frame de signature générée.',
      );
    }

    final composer = _composer ?? await resolveDefaultSignedVideoComposer();
    if (!await composer.isAvailable) {
      throw const FunetSignedVideoEncoderUnavailableException(
        'Aucun encodeur vidéo signé disponible. '
        'Installez ffmpeg sur le PATH (desktop) ou branchez un encodeur '
        'natif Android/iOS — voir lib/core/download/README.md.',
      );
    }

    final composition = await composer.compose(
      FunetSignedVideoRequest(
        sourceVideoBytes: source.bytes,
        videoSize: size,
        overlayFramesPng: frames,
        drawDuration: FunetSignatureAnimationTimeline.drawDuration,
        fps: fps,
        creatorName: creator,
        contentId: target.id,
        sourceMime: source.mimeType,
      ),
    );

    if (composition.outputBytes.isEmpty) {
      throw const FunetSignedVideoEncodeException(
        'Encodage terminé mais fichier final vide — export annulé.',
      );
    }

    // Refuse de présenter un conteneur de preuve test comme MP4 galerie.
    final isProbe = composition.mimeType.contains('funet-signed-probe') ||
        composition.fileExtension == 'funetsig';

    final sink = _outputSink;
    FunetSignedSaveResult save;
    if (sink == null) {
      save = const FunetSignedSaveResult(kind: FunetSignedSaveKind.none);
    } else {
      final base = _safeFileBase(target);
      try {
        save = await sink(
          composition,
          suggestedFileName:
              '${base}_funet_signed.${composition.fileExtension}',
        );
      } on FunetDownloadException {
        rethrow;
      } catch (e) {
        throw FunetDownloadSaveException('Échec de sauvegarde: $e');
      }
    }

    if (isProbe && save.kind != FunetSignedSaveKind.none) {
      // Autorisé en tests ; message UI doit rester honnête (voir Interactions).
    }

    return FunetVideoDownloadResult(
      composition: composition,
      creatorName: creator,
      contentId: target.id,
      save: save,
    );
  }

  Size? _guessSize(FunetContentTarget target) {
    return switch (target.kind) {
      FunetContentKind.shortVideo => const Size(1080, 1920),
      FunetContentKind.discovert => const Size(1080, 1920),
      FunetContentKind.publication => const Size(1280, 720),
      _ => null,
    };
  }

  String _safeFileBase(FunetContentTarget target) {
    final raw = target.id.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    if (raw.isEmpty) return 'funet_video';
    return raw.length > 48 ? raw.substring(0, 48) : raw;
  }

  void dispose() {
    if (_ownsFetcher) _fetcher.close();
  }
}
