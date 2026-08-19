import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/models/live_stream.dart';
import 'package:funet/core/models/post_models.dart';

/// Types de contenu publiables FUNET — extensible.
enum FunetPublicationKind {
  futext,
  photo,
  video,
  discovert,
  shortLive,
  live,
  flowVideo,
  photoVideo,
  gallery,
}

extension FunetPublicationKindLabel on FunetPublicationKind {
  /// Label discret affiché en haut de carte.
  String get discreteLabel => switch (this) {
        FunetPublicationKind.futext => 'Futext',
        FunetPublicationKind.photo => 'Photo',
        FunetPublicationKind.video => 'Long Video',
        FunetPublicationKind.discovert => 'Discovert',
        FunetPublicationKind.shortLive => 'Short Live',
        FunetPublicationKind.live => 'Live',
        FunetPublicationKind.flowVideo => 'Flow Video',
        FunetPublicationKind.photoVideo => 'Vidéo',
        FunetPublicationKind.gallery => 'Fusion Photos',
      };
}

/// Contexte structuré transmis à JARVIS pour expliquer une publication.
class FunetPublicationContext {
  const FunetPublicationContext({
    required this.publicationId,
    required this.kind,
    required this.author,
    required this.content,
    this.mediaUrl,
    this.metadata = const {},
  });

  final String publicationId;
  final FunetPublicationKind kind;
  final String author;
  final String content;
  final String? mediaUrl;
  final Map<String, dynamic> metadata;

  Map<String, dynamic> toJson() => {
        'publicationId': publicationId,
        'publicationType': kind.name,
        'publicationTypeLabel': kind.discreteLabel,
        'author': author,
        'content': content,
        'media': mediaUrl,
        'metadata': metadata,
      };

  factory FunetPublicationContext.fromPublication(Publication post) {
    final kind = post.fromEndedLive
        ? FunetPublicationKind.live
        : switch (post.type) {
            PublicationType.fuText => FunetPublicationKind.futext,
            PublicationType.photo => FunetPublicationKind.photo,
            PublicationType.longVideo => FunetPublicationKind.video,
            PublicationType.discovert => FunetPublicationKind.discovert,
          };
    return FunetPublicationContext(
      publicationId: post.id,
      kind: kind,
      author: post.authorName,
      content: post.isDiscovert
          ? (post.discovertTitle ?? post.caption)
          : post.caption,
      mediaUrl: post.mediaUrl.isEmpty ? null : post.mediaUrl,
      metadata: {
        if (post.discovertTitle != null) 'title': post.discovertTitle,
        if (post.eventTime != null)
          'eventTime': post.eventTime!.toIso8601String(),
        if (post.fromEndedLive) 'fromEndedLive': true,
        if (post.liveEndedAt != null)
          'liveEndedAt': post.liveEndedAt!.toIso8601String(),
        if (post.sourceLiveId != null) 'sourceLiveId': post.sourceLiveId,
        'likes': post.likes,
        'views': post.views,
      },
    );
  }

  factory FunetPublicationContext.fromFlowClip(FlowClip clip) {
    final kind = clip.isShortLive
        ? FunetPublicationKind.shortLive
        : clip.isLive
            ? FunetPublicationKind.live
            : clip.isPhotoVideo
                ? FunetPublicationKind.photoVideo
                : FunetPublicationKind.flowVideo;
    return FunetPublicationContext(
      publicationId: clip.id,
      kind: kind,
      author: clip.author,
      content: clip.caption,
      mediaUrl: clip.mediaUrl,
      metadata: {
        if (clip.sourceLiveTitle != null)
          'sourceLiveTitle': clip.sourceLiveTitle,
        if (clip.liveDurationMinutes != null)
          'durationMinutes': clip.liveDurationMinutes,
        if (clip.photoVideoProjectId != null)
          'photoVideoProjectId': clip.photoVideoProjectId,
        if (clip.durationSeconds != null)
          'durationSeconds': clip.durationSeconds,
        'views': clip.viewsLabel,
      },
    );
  }

  factory FunetPublicationContext.fromLiveStream(LiveStream stream) {
    return FunetPublicationContext(
      publicationId: stream.id,
      kind: FunetPublicationKind.live,
      author: stream.authorHandle,
      content: stream.title,
      mediaUrl: stream.mediaUrl,
      metadata: {
        'topic': stream.topic,
        'viewers': stream.viewerCount,
      },
    );
  }
}
