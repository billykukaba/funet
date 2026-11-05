import 'package:funet/core/channels/funet_channel.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/models/user_profile.dart';

/// Résolution d’affichage d’auteur pour une [Publication].
///
/// Ne remplace pas [authorName] / [authorAvatar] stockés ; sert à décider
/// si l’on traite l’auteur comme le compte courant, une Chaîne, etc.
abstract final class FunetPublicationIdentity {
  /// Avatar de secours cohérent pour une Chaîne sans image.
  static String channelFallbackAvatar(String channelId) =>
      'https://picsum.photos/seed/funet-channel-$channelId/200';

  static String channelAvatarUrl(FunetChannel channel) {
    final url = channel.profileImageUrl?.trim();
    if (url != null && url.isNotEmpty) return url;
    return channelFallbackAvatar(channel.id);
  }

  /// true si la publication est personnelle et correspond à [me].
  ///
  /// Les publications de Chaîne ne sont jamais « moi » au sens profil
  /// personnel (le propriétaire n’est pas l’auteur visible).
  static bool isPersonalCurrentUser(Publication post, UserProfile me) {
    if (post.isChannelAuthor) return false;
    final uid = post.authorUserId?.trim();
    if (uid != null && uid.isNotEmpty) {
      return uid == me.id;
    }
    // Legacy mocks : comparaison par nom affiché uniquement.
    return post.authorName == me.displayName ||
        post.authorName.toLowerCase() == me.username;
  }

  /// Libellé court pour badge UI (Chaîne FUNET).
  static String? authorKindBadgeLabel(Publication post) {
    if (post.isChannelAuthor) return 'Chaîne';
    return null;
  }
}
