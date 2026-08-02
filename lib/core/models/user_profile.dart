import 'package:funet/core/user/funet_username.dart';

enum MessagingPrivacy { public, secure }

enum SubscriptionType { free, premium }

class UserProfile {
  UserProfile({
    required this.id,
    required String username,
    String? displayName,
    required this.bio,
    required this.profilePicture,
    required this.coverImage,
    required this.followersCount,
    required this.likesCount,
    required this.country,
    required this.city,
    required this.online,
    required this.messagingPrivacy,
    required this.achievements,
    required this.subscriptionType,
    required this.createdAt,
  })  : displayName = (displayName ?? username).trim().isEmpty
            ? 'FUNET User'
            : (displayName ?? username).trim(),
        username = FunetUsername.normalizeUsername(
          displayName != null ? username : username,
        );

  final String id;

  /// Nom affiché réel (ex. Billy Kukaba).
  final String displayName;

  /// Identifiant unique sans @ (ex. billykukaba).
  final String username;

  final String bio;
  final String profilePicture;
  final String coverImage;
  final int followersCount;
  final int likesCount;
  final String country;
  final String city;
  final bool online;
  final MessagingPrivacy messagingPrivacy;
  final List<String> achievements;
  final SubscriptionType subscriptionType;
  final DateTime createdAt;

  /// Alias demandé — photo de profil.
  String get profilePhotoUrl => profilePicture;

  /// Alias demandé — photo de couverture.
  String get coverPhotoUrl => coverImage;

  /// Handle UI : @username
  String get handle => FunetUsername.formatHandle(username);

  /// Couverture utilisable (évite avatar réutilisé comme cover cassée).
  bool get hasDistinctCover {
    final cover = coverImage.trim();
    if (cover.isEmpty) return false;
    return cover != profilePicture;
  }

  bool get hasProfilePicture => profilePicture.trim().isNotEmpty;

  UserProfile copyWith({
    String? id,
    String? username,
    String? displayName,
    String? bio,
    String? profilePicture,
    String? coverImage,
    int? followersCount,
    int? likesCount,
    String? country,
    String? city,
    bool? online,
    MessagingPrivacy? messagingPrivacy,
    List<String>? achievements,
    SubscriptionType? subscriptionType,
    DateTime? createdAt,
    bool clearProfilePicture = false,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      profilePicture:
          clearProfilePicture ? '' : (profilePicture ?? this.profilePicture),
      coverImage: coverImage ?? this.coverImage,
      followersCount: followersCount ?? this.followersCount,
      likesCount: likesCount ?? this.likesCount,
      country: country ?? this.country,
      city: city ?? this.city,
      online: online ?? this.online,
      messagingPrivacy: messagingPrivacy ?? this.messagingPrivacy,
      achievements: achievements ?? this.achievements,
      subscriptionType: subscriptionType ?? this.subscriptionType,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
