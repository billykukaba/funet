import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/data/live_mock_data.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/data/profile_mock_data.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/models/profile_content_item.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/story/status_state_repository.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/user/funet_username.dart';

/// Quatre catégories du profil. Chacune lit un modèle déjà présent.
enum ProfileShelf { contenus, fuTexte, lives, statut }

String profileShelfLabel(ProfileShelf shelf) {
  switch (shelf) {
    case ProfileShelf.contenus:
      return 'Contenus';
    case ProfileShelf.fuTexte:
      return 'Futexte';
    case ProfileShelf.lives:
      return 'Lives';
    case ProfileShelf.statut:
      return 'Statut';
  }
}

String profileShelfEmptyMessage(ProfileShelf shelf) {
  switch (shelf) {
    case ProfileShelf.contenus:
      return 'Aucune photo ni vidéo pour le moment.';
    case ProfileShelf.fuTexte:
      return 'Aucun Futexte pour le moment.';
    case ProfileShelf.lives:
      return 'Aucun live enregistré pour le moment.';
    case ProfileShelf.statut:
      return 'Aucun statut pour le moment.';
  }
}

bool profileAuthorMatches(UserProfile user, String raw) {
  final candidate = FunetUsername.normalizeUsername(raw);
  if (candidate.isEmpty) return false;
  return candidate == user.username ||
      candidate == FunetUsername.normalizeUsername(user.displayName);
}

/// Photos et vidéos du fil, plus les clips Flow dont le type est une vidéo.
/// Un Futexte, un live ou un statut n’entre pas ici.
List<ProfileContentItem> profileContenusFor(UserProfile user) {
  final items = <ProfileContentItem>[];
  final seen = <String>{};
  for (final publication in MockData.publications) {
    if (!ProfileMockData.belongsTo(publication, user)) continue;
    if (publication.type != PublicationType.photo &&
        publication.type != PublicationType.longVideo) {
      continue;
    }
    final item = ProfileContentItem.fromPublication(publication);
    if (seen.add(item.id)) items.add(item);
  }
  for (final clip in FlowMockData.shortVideos) {
    if (clip.type != FlowClipType.shortVideo &&
        clip.type != FlowClipType.longVideo) {
      continue;
    }
    if (!profileAuthorMatches(user, clip.author)) continue;
    final id = clip.clipId ?? clip.mediaUrl;
    if (!seen.add(id)) continue;
    items.add(
      ProfileContentItem(
        id: id,
        title: clip.caption,
        imageUrl: clip.mediaUrl,
        typeLabel: 'Vidéo',
        likes: 0,
        views: 0,
        detailLabel: clip.viewsLabel == null ? 'Vidéo' : '${clip.viewsLabel} vues',
      ),
    );
  }
  return items;
}

/// Uniquement [PublicationType.fuText]. Un texte qui parle d’un live reste un Futexte.
List<ProfileContentItem> profileFuTexteFor(UserProfile user) {
  return [
    for (final publication in MockData.publications)
      if (ProfileMockData.belongsTo(publication, user) &&
          publication.type == PublicationType.fuText)
        ProfileContentItem.fromPublication(publication),
  ];
}

/// Lives confirmés par [LiveStream] ou par un clip Flow de type live.
/// L’extrait Short Live d’un live déjà listé n’est pas ajouté une seconde fois.
List<ProfileContentItem> profileLivesFor(UserProfile user) {
  final items = <ProfileContentItem>[];
  final seenIds = <String>{};
  final seenTitles = <String>{};
  for (final stream in LiveMockData.liveStreams) {
    if (!profileAuthorMatches(user, stream.authorHandle)) continue;
    seenIds.add(stream.id);
    seenTitles.add(stream.title.trim());
    items.add(
      ProfileContentItem(
        id: stream.id,
        title: stream.title,
        imageUrl: stream.mediaUrl,
        typeLabel: 'Live',
        likes: 0,
        views: stream.viewerCount,
        detailLabel: '${_compactCount(stream.viewerCount)} spectateurs',
      ),
    );
  }
  for (final clip in [...FlowMockData.liveStreams, ...FlowMockData.shortVideos]) {
    final isLive = clip.type == FlowClipType.live || clip.type == FlowClipType.shortLive;
    if (!isLive || !profileAuthorMatches(user, clip.author)) continue;
    if (clip.sourceLiveId != null && seenIds.contains(clip.sourceLiveId)) {
      continue;
    }
    if (seenTitles.contains(clip.caption.trim())) continue;
    final id = clip.sourceLiveId ?? clip.clipId ?? clip.mediaUrl;
    if (!seenIds.add(id)) continue;
    seenTitles.add(clip.caption.trim());
    items.add(
      ProfileContentItem(
        id: id,
        title: clip.caption,
        imageUrl: clip.mediaUrl,
        typeLabel: 'Live',
        likes: 0,
        views: 0,
        detailLabel: clip.liveDurationMinutes == null
            ? 'Live'
            : 'Live · ${clip.liveDurationMinutes} min',
      ),
    );
  }
  return items;
}

/// Statuts du dépôt déjà utilisé par la bande de statuts. Pas les Futextes.
List<ProfileContentItem> profileStatutsFor(UserProfile user) {
  final mine = FunetCurrentUserStore.instance.isCurrentUserId(user.id);
  final items = <ProfileContentItem>[];
  final seen = <String>{};
  for (final entry in StatusStateRepository.instance.entries) {
    final ownsId = entry.id == 'status-${user.id}';
    final ownsName = profileAuthorMatches(user, entry.author);
    final ownsMine = mine && entry.isMine;
    if (!ownsId && !ownsName && !ownsMine) continue;
    if (!seen.add(entry.id)) continue;
    items.add(
      ProfileContentItem(
        id: entry.id,
        title: entry.caption,
        imageUrl: entry.imageUrl,
        typeLabel: 'Statut',
        likes: 0,
        views: 0,
        detailLabel: 'Statut',
      ),
    );
  }
  return items;
}

List<ProfileContentItem> profileShelfItems(UserProfile user, ProfileShelf shelf) {
  switch (shelf) {
    case ProfileShelf.contenus:
      return profileContenusFor(user);
    case ProfileShelf.fuTexte:
      return profileFuTexteFor(user);
    case ProfileShelf.lives:
      return profileLivesFor(user);
    case ProfileShelf.statut:
      return profileStatutsFor(user);
  }
}

String _compactCount(int value) {
  if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
  return '$value';
}
