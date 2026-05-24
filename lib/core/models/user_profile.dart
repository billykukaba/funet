enum MessagingPrivacy { public, secure }

enum SubscriptionType { free, premium }

class UserProfile {
  const UserProfile({
    required this.id,
    required this.username,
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
  });

  final String id;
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
}
