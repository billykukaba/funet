import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/download/funet_download_policy.dart';
import 'package:funet/core/models/live_stream.dart';
import 'package:funet/core/models/post_models.dart';

enum FunetContentKind {
  publication,
  fuText,
  discovert,
  shortVideo,
  live,
}

/// Identifies content for reactions, comments, search, and share.
class FunetContentTarget {
  const FunetContentTarget({
    required this.id,
    required this.title,
    required this.kind,
    this.subtitle,
    this.mediaUrl,
    this.isDiscovert = false,
    this.creatorName,
    this.downloadsEnabled = true,
    this.treatAsVideo = false,
  });

  final String id;
  final String title;
  final FunetContentKind kind;
  final String? subtitle;
  final String? mediaUrl;
  final bool isDiscovert;

  /// Nom du créateur original (publication / clip) — jamais le téléchargeur.
  final String? creatorName;

  /// Restriction créateur / publication (défaut true si non fourni).
  final bool downloadsEnabled;

  /// Indique explicitement un média vidéo (ex. PublicationType.longVideo).
  final bool treatAsVideo;

  /// Bouton télécharger visible (hors Live / FuText, média présent, autorisé).
  bool get supportsDownload =>
      downloadsEnabled &&
      kind != FunetContentKind.fuText &&
      kind != FunetContentKind.live &&
      (mediaUrl?.isNotEmpty ?? false);

  /// Pipeline signature vidéo : téléchargement + brûlage.
  bool get supportsSignedVideoDownload {
    if (!supportsDownload) return false;
    if (treatAsVideo && !FunetDownloadPolicy.looksLikeImageUrl(mediaUrl!)) {
      return true;
    }
    final url = mediaUrl;
    if (url == null) return false;
    return FunetDownloadPolicy.looksLikeVideoUrl(url) ||
        (kind == FunetContentKind.shortVideo &&
            !FunetDownloadPolicy.looksLikeImageUrl(url));
  }

  /// Pipeline signature photo : téléchargement + brûlage PNG.
  bool get supportsSignedPhotoDownload {
    if (!supportsDownload) return false;
    if (treatAsVideo && !FunetDownloadPolicy.looksLikeImageUrl(mediaUrl!)) {
      return false;
    }
    final url = mediaUrl;
    if (url == null) return false;
    return FunetDownloadPolicy.looksLikeImageUrl(url);
  }

  bool get supportsMoreMenu =>
      kind == FunetContentKind.publication ||
      kind == FunetContentKind.shortVideo ||
      kind == FunetContentKind.live;

  factory FunetContentTarget.fromPublication(Publication post) {
    final kind = switch (post.type) {
      PublicationType.fuText => FunetContentKind.fuText,
      PublicationType.discovert => FunetContentKind.discovert,
      _ => FunetContentKind.publication,
    };
    return FunetContentTarget(
      id: post.id,
      title: post.isDiscovert
          ? (post.discovertTitle ?? post.caption)
          : post.caption,
      kind: kind,
      subtitle: post.authorName,
      creatorName: post.authorName,
      mediaUrl: post.mediaUrl.isNotEmpty ? post.mediaUrl : null,
      isDiscovert: post.isDiscovert,
      treatAsVideo: post.isLongVideo,
    );
  }

  factory FunetContentTarget.fromFlowClip(FlowClip clip) {
    final isLiveLike = clip.isLive || clip.isShortLive;
    return FunetContentTarget(
      id: 'flow-${clip.author}-${clip.caption.hashCode}',
      title: clip.caption,
      kind: isLiveLike ? FunetContentKind.live : FunetContentKind.shortVideo,
      subtitle: clip.author,
      creatorName: clip.author,
      mediaUrl: clip.mediaUrl,
      // Short Live / Live : pas de téléchargement signé.
      downloadsEnabled: !isLiveLike,
      treatAsVideo: !isLiveLike,
    );
  }

  factory FunetContentTarget.fromLiveStream(LiveStream stream) {
    return FunetContentTarget(
      id: stream.id,
      title: stream.title,
      kind: FunetContentKind.live,
      subtitle: stream.authorHandle,
      creatorName: stream.authorHandle,
      mediaUrl: stream.mediaUrl,
      downloadsEnabled: false,
      treatAsVideo: false,
    );
  }
}
