import 'package:funet/core/models/post_models.dart';

/// Compact grid tile for profile Publications / Visibilités sections.
class ProfileContentItem {
  const ProfileContentItem({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.typeLabel,
    required this.likes,
    required this.views,
    this.type,
    this.detailLabel,
  });

  final String id;
  final String title;
  final String imageUrl;
  final String typeLabel;
  final int likes;
  final int views;
  final PublicationType? type;

  /// Texte déjà porté par la source. Évite d’afficher des likes ou des vues absents.
  final String? detailLabel;

  factory ProfileContentItem.fromPublication(Publication publication) {
    final image = publication.mediaUrl.isNotEmpty
        ? publication.mediaUrl
        : 'https://picsum.photos/seed/${publication.id}/600/900';

    return ProfileContentItem(
      id: publication.id,
      title: publication.isDiscovert
          ? (publication.discovertTitle ?? publication.caption)
          : publication.caption,
      imageUrl: image,
      typeLabel: _typeLabel(publication.type),
      likes: publication.likes,
      views: publication.views,
      type: publication.type,
    );
  }

  static String _typeLabel(PublicationType type) {
    switch (type) {
      case PublicationType.photo:
        return 'Photo';
      case PublicationType.longVideo:
        return 'Vidéo';
      case PublicationType.fuText:
        return 'FuText';
      case PublicationType.discovert:
        return 'Discovert';
    }
  }
}
