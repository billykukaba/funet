import 'package:funet/core/data/flow_mock_data.dart';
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
  });

  final String id;
  final String title;
  final FunetContentKind kind;
  final String? subtitle;
  final String? mediaUrl;
  final bool isDiscovert;

  bool get supportsDownload =>
      kind != FunetContentKind.fuText && (mediaUrl?.isNotEmpty ?? false);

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
      mediaUrl: post.mediaUrl.isNotEmpty ? post.mediaUrl : null,
      isDiscovert: post.isDiscovert,
    );
  }

  factory FunetContentTarget.fromFlowClip(FlowClip clip) {
    return FunetContentTarget(
      id: 'flow-${clip.author}-${clip.caption.hashCode}',
      title: clip.caption,
      kind: clip.isLive ? FunetContentKind.live : FunetContentKind.shortVideo,
      subtitle: clip.author,
      mediaUrl: clip.mediaUrl,
    );
  }

  factory FunetContentTarget.fromLiveStream(LiveStream stream) {
    return FunetContentTarget(
      id: stream.id,
      title: stream.title,
      kind: FunetContentKind.live,
      subtitle: stream.authorHandle,
      mediaUrl: stream.mediaUrl,
    );
  }
}
