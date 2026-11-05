import 'package:funet/core/channels/funet_channel.dart';
import 'package:funet/core/channels/funet_channel_repository.dart';
import 'package:funet/core/models/post_models.dart';

/// Refus de publier sous une identité de Chaîne (contrôle local mock).
class FunetPublicationAuthException implements Exception {
  FunetPublicationAuthException(this.message);
  final String message;

  @override
  String toString() => 'FunetPublicationAuthException: $message';
}

/// Autorisation locale de publier sous une Chaîne.
///
/// **Limites de sécurité (honnêtes)** :
/// - identité acteur = id fourni par l’appelant (souvent
///   [FunetCurrentUserStore], mock session) ;
/// - propriété = [FunetChannel.isOwnedBy] via dépôt mémoire ;
/// - aucun contrôle serveur, aucun JWT, aucune ACL distante ;
/// - un futur backend devra re-vérifier ownership / rôles.
abstract final class FunetPublicationAuth {
  /// Vérifie qu’[actorUserId] peut publier au nom de [channelId].
  ///
  /// Retourne la Chaîne si autorisé ; lève sinon.
  static FunetChannel requireCanPublishAsChannel({
    required String actorUserId,
    required String channelId,
    FunetChannelRepository? repository,
  }) {
    final actor = actorUserId.trim();
    final id = channelId.trim();
    if (actor.isEmpty) {
      throw FunetPublicationAuthException(
        'Utilisateur acteur manquant — publication sous Chaîne refusée.',
      );
    }
    if (id.isEmpty) {
      throw FunetPublicationAuthException(
        'Identifiant de Chaîne manquant.',
      );
    }

    final repo = repository ?? LocalFunetChannelRepository.instance;
    final channel = repo.getById(id);
    if (channel == null || !channel.isActive) {
      throw FunetPublicationAuthException(
        'Cette Chaîne est introuvable ou inactive.',
      );
    }
    if (!channel.isOwnedBy(actor)) {
      throw FunetPublicationAuthException(
        'Vous n’êtes pas autorisé à publier sous cette Chaîne.',
      );
    }
    return channel;
  }

  /// true si l’acteur peut publier sous la Chaîne (sans exception).
  static bool canPublishAsChannel({
    required String actorUserId,
    required String channelId,
    FunetChannelRepository? repository,
  }) {
    try {
      requireCanPublishAsChannel(
        actorUserId: actorUserId,
        channelId: channelId,
        repository: repository,
      );
      return true;
    } on FunetPublicationAuthException {
      return false;
    }
  }

  /// Valide l’attribution demandée avant création.
  static void assertPublishIdentity({
    required PublicationAuthorKind authorKind,
    required String actorUserId,
    String? channelId,
    FunetChannelRepository? repository,
  }) {
    Publication.validateAuthorAttribution(
      authorKind: authorKind,
      authorUserId: actorUserId,
      channelId: channelId,
    );
    if (authorKind == PublicationAuthorKind.channel) {
      requireCanPublishAsChannel(
        actorUserId: actorUserId,
        channelId: channelId!,
        repository: repository,
      );
    }
  }
}
