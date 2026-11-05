import 'package:funet/core/models/publication_badge_kind.dart';

enum PublicationType { photo, longVideo, fuText, discovert }

/// Visual theme for FuText publications.
enum FuTextAesthetic {
  neonGlow,
  elegantWave,
  cyberMinimal,
  softGradient,
}

/// Identité d’auteur d’une [Publication] — personnelle ou Chaîne.
///
/// Les champs d’affichage [Publication.authorName] / [Publication.authorAvatar]
/// restent pour compatibilité UI ; l’identité réelle est [authorKind] +
/// [authorUserId] / [channelId].
enum PublicationAuthorKind {
  /// Compte personnel (comportement historique par défaut).
  personal,

  /// Publication attribuée à une Chaîne FUNET.
  channel,
}

/// Erreur de cohérence d’attribution d’auteur (pas une erreur réseau).
class PublicationAuthorAttributionException implements Exception {
  PublicationAuthorAttributionException(this.message);
  final String message;

  @override
  String toString() => 'PublicationAuthorAttributionException: $message';
}

class Publication {
  const Publication({
    required this.id,
    required this.authorName,
    required this.authorAvatar,
    required this.type,
    required this.caption,
    required this.mediaUrl,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.views,
    this.eventTime,
    this.fuTextAesthetic,
    this.discovertTitle,
    this.authorKind = PublicationAuthorKind.personal,
    this.authorUserId,
    this.channelId,
    this.soundId,
    this.publishedAt,
    this.badgeKind,
    this.liveHeldAt,
  });

  final String id;

  /// Nom affiché (profil ou Chaîne) — ne constitue pas une preuve d’identité.
  final String authorName;

  /// Avatar affiché — ne constitue pas une preuve d’identité.
  final String authorAvatar;

  final PublicationType type;
  final String caption;
  final String mediaUrl;
  final int likes;
  final int comments;
  final int shares;
  final int views;
  final DateTime? eventTime;
  final FuTextAesthetic? fuTextAesthetic;
  final String? discovertTitle;

  /// Type d’auteur. Défaut [PublicationAuthorKind.personal] (mocks legacy).
  final PublicationAuthorKind authorKind;

  /// Id compte personnel lorsque l’auteur est personnel (optionnel pour mocks).
  final String? authorUserId;

  /// Id Chaîne lorsque [authorKind] == [PublicationAuthorKind.channel].
  final String? channelId;

  /// Son réutilisé par cette publication. Null : aucun son associé.
  final String? soundId;

  /// Date de publication éditoriale. Null pour les publications déjà en place.
  final DateTime? publishedAt;

  /// Badge Home explicite. Null : déduit de [type].
  final PublicationBadgeKind? badgeKind;

  /// Heure du direct d’origine, pour un replay « LIVE PASSÉ ».
  final DateTime? liveHeldAt;

  /// Badge affiché. Les publications sans [badgeKind] gardent leur type.
  PublicationBadgeKind get resolvedBadgeKind {
    final explicit = badgeKind;
    if (explicit != null) return explicit;
    return switch (type) {
      PublicationType.photo => PublicationBadgeKind.photo,
      PublicationType.longVideo => PublicationBadgeKind.video,
      PublicationType.fuText => PublicationBadgeKind.futext,
      PublicationType.discovert => PublicationBadgeKind.discovert,
    };
  }

  /// Date affichée : publication, puis [eventTime], puis un décalage stable.
  DateTime get resolvedPublishedAt {
    final published = publishedAt;
    if (published != null) return published;
    final event = eventTime;
    if (event != null) return event;
    final h = id.hashCode.abs();
    return DateTime.now().subtract(Duration(minutes: 10 + (h % 400)));
  }

  bool get isFuText => type == PublicationType.fuText;
  bool get isDiscovert => type == PublicationType.discovert;
  bool get isLongVideo => type == PublicationType.longVideo;

  bool get isChannelAuthor => authorKind == PublicationAuthorKind.channel;
  bool get isPersonalAuthor => authorKind == PublicationAuthorKind.personal;

  /// Valide la cohérence d’attribution (personnelle XOR Chaîne).
  ///
  /// Règles :
  /// - personnel : [channelId] doit être absent / vide ;
  /// - Chaîne : [channelId] non vide ; pas d’attribution contradictoire.
  ///
  /// Ne vérifie **pas** l’autorisation de publier (voir
  /// [FunetPublicationAuth]).
  static void validateAuthorAttribution({
    required PublicationAuthorKind authorKind,
    String? authorUserId,
    String? channelId,
  }) {
    final ch = channelId?.trim();
    final hasChannel = ch != null && ch.isNotEmpty;

    switch (authorKind) {
      case PublicationAuthorKind.personal:
        if (hasChannel) {
          throw PublicationAuthorAttributionException(
            'Une publication personnelle ne peut pas avoir de channelId.',
          );
        }
      case PublicationAuthorKind.channel:
        if (!hasChannel) {
          throw PublicationAuthorAttributionException(
            'Une publication de Chaîne exige un channelId non vide.',
          );
        }
    }
  }

  /// Construit une publication après validation d’attribution.
  factory Publication.withAuthor({
    required String id,
    required String authorName,
    required String authorAvatar,
    required PublicationType type,
    required String caption,
    required String mediaUrl,
    required int likes,
    required int comments,
    required int shares,
    required int views,
    required PublicationAuthorKind authorKind,
    String? authorUserId,
    String? channelId,
    String? soundId,
    DateTime? eventTime,
    FuTextAesthetic? fuTextAesthetic,
    String? discovertTitle,
    DateTime? publishedAt,
    PublicationBadgeKind? badgeKind,
    DateTime? liveHeldAt,
  }) {
    validateAuthorAttribution(
      authorKind: authorKind,
      authorUserId: authorUserId,
      channelId: channelId,
    );
    return Publication(
      id: id,
      authorName: authorName,
      authorAvatar: authorAvatar,
      type: type,
      caption: caption,
      mediaUrl: mediaUrl,
      likes: likes,
      comments: comments,
      shares: shares,
      views: views,
      eventTime: eventTime,
      fuTextAesthetic: fuTextAesthetic,
      discovertTitle: discovertTitle,
      authorKind: authorKind,
      authorUserId: authorUserId,
      channelId: channelId?.trim().isEmpty == true ? null : channelId?.trim(),
      soundId: soundId?.trim().isEmpty == true ? null : soundId?.trim(),
      publishedAt: publishedAt,
      badgeKind: badgeKind,
      liveHeldAt: liveHeldAt,
    );
  }
}

class RankingEntry {
  const RankingEntry({
    required this.name,
    required this.country,
    required this.likes,
    required this.rank,
    required this.avatarUrl,
  });

  final String name;
  final String country;
  final int likes;
  final int rank;
  final String avatarUrl;
}
