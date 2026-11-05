/// Relations sociales FUNET — suivi personnel ≠ amitié ≠ messagerie ≠ Premium.
///
/// [UserRelationship.isFollowing] = suivi de **compte personnel**.
/// Abonnement Chaîne : contrat [FunetSocialRelationKind.channelSubscribe]
/// (phase Chaînes) — pas stocké ici tant qu’il n’y a pas d’entité Chaîne.
/// Persistance actuelle : [LocalRelationshipRepository] en mémoire (mock).
library;

import 'package:funet/core/social/funet_social_relation_kind.dart';

export 'package:funet/core/social/funet_social_relation_kind.dart';

enum RelationshipState {
  none,
  following,
  followedBy,
  mutualFollowing,
  friend,
  blocked,
  restricted,
}

class UserRelationship {
  UserRelationship({
    required this.userId,
    required this.targetUserId,
    this.isFollowing = false,
    this.isFollowedBy = false,
    this.isBlocked = false,
    this.isRestricted = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String userId;
  final String targetUserId;
  bool isFollowing;
  bool isFollowedBy;
  bool isBlocked;
  bool isRestricted;
  final DateTime createdAt;
  DateTime updatedAt;

  /// Amitié = abonnement réciproque (et non bloqué).
  bool get isFriend =>
      isFollowing && isFollowedBy && !isBlocked && !isRestricted;

  bool get isMutualFollowing => isFollowing && isFollowedBy && !isBlocked;

  RelationshipState get state {
    if (isBlocked) return RelationshipState.blocked;
    if (isRestricted) return RelationshipState.restricted;
    if (isFriend) return RelationshipState.friend;
    if (isMutualFollowing) return RelationshipState.mutualFollowing;
    if (isFollowing) return RelationshipState.following;
    if (isFollowedBy) return RelationshipState.followedBy;
    return RelationshipState.none;
  }
}

abstract class RelationshipRepository {
  UserRelationship get(String userId, String targetUserId);
  List<UserRelationship> followingOf(String userId);
  List<UserRelationship> followersOf(String userId);
  List<UserRelationship> friendsOf(String userId);
  Future<UserRelationship> follow(String userId, String targetUserId);
  Future<UserRelationship> unfollow(String userId, String targetUserId);
  Future<UserRelationship> block(String userId, String targetUserId);
  Future<UserRelationship> unblock(String userId, String targetUserId);
  Future<UserRelationship> restrict(String userId, String targetUserId);
}

/// Implémentation locale clairement mock — pas de sync serveur.
class LocalRelationshipRepository extends RelationshipRepository {
  LocalRelationshipRepository._();
  static final LocalRelationshipRepository instance =
      LocalRelationshipRepository._();

  final Map<String, UserRelationship> _byPair = {};

  String _key(String a, String b) => '$a->$b';

  @override
  UserRelationship get(String userId, String targetUserId) {
    return _byPair.putIfAbsent(
      _key(userId, targetUserId),
      () => UserRelationship(userId: userId, targetUserId: targetUserId),
    );
  }

  void _touch(UserRelationship r) {
    r.updatedAt = DateTime.now();
    _byPair[_key(r.userId, r.targetUserId)] = r;
  }

  @override
  Future<UserRelationship> follow(String userId, String targetUserId) async {
    final mine = get(userId, targetUserId);
    if (mine.isBlocked) return mine;
    // Idempotent — pas de doublon de relation.
    if (mine.isFollowing) return mine;
    mine.isFollowing = true;
    _touch(mine);

    final theirs = get(targetUserId, userId);
    theirs.isFollowedBy = true;
    _touch(theirs);
    return mine;
  }

  @override
  Future<UserRelationship> unfollow(String userId, String targetUserId) async {
    final mine = get(userId, targetUserId);
    if (!mine.isFollowing) return mine;
    mine.isFollowing = false;
    _touch(mine);

    final theirs = get(targetUserId, userId);
    theirs.isFollowedBy = false;
    _touch(theirs);
    return mine;
  }

  @override
  Future<UserRelationship> block(String userId, String targetUserId) async {
    final mine = get(userId, targetUserId);
    mine.isBlocked = true;
    mine.isFollowing = false;
    mine.isRestricted = false;
    _touch(mine);
    return mine;
  }

  @override
  Future<UserRelationship> unblock(String userId, String targetUserId) async {
    final mine = get(userId, targetUserId);
    mine.isBlocked = false;
    _touch(mine);
    return mine;
  }

  @override
  Future<UserRelationship> restrict(String userId, String targetUserId) async {
    final mine = get(userId, targetUserId);
    mine.isRestricted = true;
    _touch(mine);
    return mine;
  }

  @override
  List<UserRelationship> followingOf(String userId) => _byPair.values
      .where((r) => r.userId == userId && r.isFollowing && !r.isBlocked)
      .toList();

  @override
  List<UserRelationship> followersOf(String userId) => _byPair.values
      .where((r) => r.targetUserId == userId && r.isFollowing && !r.isBlocked)
      .toList();

  @override
  List<UserRelationship> friendsOf(String userId) =>
      _byPair.values.where((r) => r.userId == userId && r.isFriend).toList();
}
