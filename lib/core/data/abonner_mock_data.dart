class SuggestedUser {
  const SuggestedUser({
    required this.username,
    required this.country,
    required this.avatarUrl,
    required this.mutualFriends,
  });

  final String username;
  final String country;
  final String avatarUrl;
  final int mutualFriends;
}

abstract final class AbonnerMockData {
  static const discover = [
    SuggestedUser(
      username: 'PixelNova',
      country: 'UK',
      avatarUrl: 'https://picsum.photos/seed/discover-1/200',
      mutualFriends: 0,
    ),
    SuggestedUser(
      username: 'EchoWave',
      country: 'Germany',
      avatarUrl: 'https://picsum.photos/seed/discover-2/200',
      mutualFriends: 1,
    ),
  ];

  static const mutual = [
    SuggestedUser(
      username: 'Mila Craft',
      country: 'Brazil',
      avatarUrl: 'https://picsum.photos/seed/mutual-1/200',
      mutualFriends: 14,
    ),
    SuggestedUser(
      username: 'Aiko Vibe',
      country: 'Japan',
      avatarUrl: 'https://picsum.photos/seed/mutual-2/200',
      mutualFriends: 9,
    ),
  ];

  static const trending = [
    SuggestedUser(
      username: 'Billy K.',
      country: 'USA',
      avatarUrl: 'https://picsum.photos/seed/trend-1/200',
      mutualFriends: 2,
    ),
    SuggestedUser(
      username: 'NovaPulse',
      country: 'Sierra Leone',
      avatarUrl: 'https://picsum.photos/seed/trend-2/200',
      mutualFriends: 4,
    ),
  ];

  static const followBack = [
    SuggestedUser(
      username: 'Lina Okoye',
      country: 'Nigeria',
      avatarUrl: 'https://picsum.photos/seed/follow-back-1/200',
      mutualFriends: 18,
    ),
    SuggestedUser(
      username: 'Hugo Martin',
      country: 'France',
      avatarUrl: 'https://picsum.photos/seed/follow-back-2/200',
      mutualFriends: 11,
    ),
    SuggestedUser(
      username: 'Sara Benali',
      country: 'Maroc',
      avatarUrl: 'https://picsum.photos/seed/follow-back-3/200',
      mutualFriends: 7,
    ),
    SuggestedUser(
      username: 'Kenji Sato',
      country: 'Japon',
      avatarUrl: 'https://picsum.photos/seed/follow-back-4/200',
      mutualFriends: 3,
    ),
  ];

  static const suggested = [
    SuggestedUser(
      username: 'SkyRift',
      country: 'Canada',
      avatarUrl: 'https://picsum.photos/seed/suggest-1/200',
      mutualFriends: 12,
    ),
    SuggestedUser(
      username: 'OceanRae',
      country: 'Ghana',
      avatarUrl: 'https://picsum.photos/seed/suggest-2/200',
      mutualFriends: 8,
    ),
    SuggestedUser(
      username: 'LunaArc',
      country: 'France',
      avatarUrl: 'https://picsum.photos/seed/suggest-3/200',
      mutualFriends: 5,
    ),
    SuggestedUser(
      username: 'KaiZen',
      country: 'Japan',
      avatarUrl: 'https://picsum.photos/seed/suggest-4/200',
      mutualFriends: 3,
    ),
  ];
}
