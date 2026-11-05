import 'package:funet/core/interactions/discovert_favorites_store.dart';
import 'package:funet/core/integrity/integrity_repository.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/social/relationship_models.dart';
import 'package:funet/core/user/funet_current_user_store.dart';

/// Signaux locaux déjà présents — lecture seule pour personnaliser Home.
///
/// Aucune nouvelle collecte ; respecte les stores existants.
class HomeFeedSignals {
  const HomeFeedSignals({
    required this.userId,
    required this.likedContentIds,
    required this.favoriteDiscovertIds,
    required this.favoriteAuthorNames,
    required this.followingTargetIds,
  });

  final String userId;
  final Set<String> likedContentIds;
  final Set<String> favoriteDiscovertIds;
  final Set<String> favoriteAuthorNames;
  final Set<String> followingTargetIds;

  static HomeFeedSignals snapshot() {
    final user = FunetCurrentUserStore.instance.user;
    final userId = user.id.isNotEmpty ? user.id : 'local-user';
    return HomeFeedSignals(
      userId: userId,
      likedContentIds:
          LocalIntegrityRepository.instance.likedContentIdsFor(userId),
      favoriteDiscovertIds:
          DiscovertFavoritesStore.items.map((e) => e.id).toSet(),
      favoriteAuthorNames:
          DiscovertFavoritesStore.items.map((e) => e.authorName).toSet(),
      followingTargetIds: LocalRelationshipRepository.instance
          .followingOf(userId)
          .map((r) => r.targetUserId)
          .toSet(),
    );
  }

  double scorePublication(Publication post) {
    var score = 0.0;
    if (likedContentIds.contains(post.id)) score += 2.4;
    if (favoriteDiscovertIds.contains(post.id)) score += 3.0;
    if (favoriteAuthorNames.contains(post.authorName)) score += 2.2;
    // Suivis : ids utilisateur — soft match via hash de nom si id non exposé.
    final authorKey = 'name:${post.authorName.toLowerCase()}';
    if (followingTargetIds.contains(post.authorName) ||
        followingTargetIds.contains(authorKey)) {
      score += 1.8;
    }
    // Engagement déjà public sur la carte (pas de nouvelle collecte).
    score += (post.likes.clamp(0, 50000) / 50000) * 0.6;
    score += (post.comments.clamp(0, 5000) / 5000) * 0.35;
    // Découverte : bruit faible pour éviter un feed figé.
    score += (post.id.hashCode.abs() % 100) / 250;
    return score;
  }
}
