import 'package:funet/core/models/chat_message.dart';
import 'package:funet/core/models/user_profile.dart';

class ChatConversationPreview {
  ChatConversationPreview({
    required this.user,
    required this.lastMessage,
    required this.lastMessageAt,
    required this.unreadCount,
  });

  final UserProfile user;
  final String lastMessage;
  final DateTime lastMessageAt;
  final int unreadCount;
}

abstract final class ChatMockData {
  static final conversations = [
    ChatConversationPreview(
      user: UserProfile(
        id: 'u_billy',
        username: 'Billy K.',
        bio: 'Global creator · ranked #1',
        profilePicture: 'https://picsum.photos/seed/rank-1/200',
        coverImage: 'https://picsum.photos/seed/rank-cover-1/1080/540',
        followersCount: 890000,
        likesCount: 2400000,
        country: 'USA',
        city: 'Los Angeles',
        online: true,
        messagingPrivacy: MessagingPrivacy.public,
        achievements: ['#1 Global', 'Viral King'],
        subscriptionType: SubscriptionType.premium,
        createdAt: DateTime.utc(2024, 1, 5),
      ),
      lastMessage: 'Neville, si t\'as le temps viens me voir chez moi pour une affaire.',
      lastMessageAt: DateTime.now().subtract(const Duration(minutes: 2)),
      unreadCount: 1,
    ),
    ChatConversationPreview(
      user: UserProfile(
        id: 'c1',
        username: 'SkyRift',
        bio: 'Flow creator',
        profilePicture: 'https://picsum.photos/seed/chat-1/200',
        coverImage: 'https://picsum.photos/seed/chat-cover-1/900/500',
        followersCount: 1200,
        likesCount: 80200,
        country: 'Canada',
        city: 'Montreal',
        online: true,
        messagingPrivacy: MessagingPrivacy.public,
        achievements: ['Viral clip'],
        subscriptionType: SubscriptionType.free,
        createdAt: DateTime.utc(2024, 4, 2),
      ),
      lastMessage: 'On se voit en Fusion ce soir ?',
      lastMessageAt: DateTime.now().subtract(const Duration(minutes: 4)),
      unreadCount: 3,
    ),
    ChatConversationPreview(
      user: UserProfile(
        id: 'c3',
        username: 'Neville',
        bio: 'Community lead',
        profilePicture: 'https://picsum.photos/seed/chat-3/200',
        coverImage: 'https://picsum.photos/seed/chat-cover-3/900/500',
        followersCount: 4200,
        likesCount: 120400,
        country: 'UK',
        city: 'London',
        online: true,
        messagingPrivacy: MessagingPrivacy.secure,
        achievements: ['Top creator'],
        subscriptionType: SubscriptionType.premium,
        createdAt: DateTime.utc(2023, 6, 12),
      ),
      lastMessage: 'Message important — réponds quand tu peux.',
      lastMessageAt: DateTime.now().subtract(const Duration(minutes: 18)),
      unreadCount: 1,
    ),
    ChatConversationPreview(
      user: UserProfile(
        id: 'c2',
        username: 'OceanRae',
        bio: 'Voice rooms',
        profilePicture: 'https://picsum.photos/seed/chat-2/200',
        coverImage: 'https://picsum.photos/seed/chat-cover-2/900/500',
        followersCount: 850,
        likesCount: 61220,
        country: 'Ghana',
        city: 'Accra',
        online: false,
        messagingPrivacy: MessagingPrivacy.secure,
        achievements: ['Fusion regular'],
        subscriptionType: SubscriptionType.free,
        createdAt: DateTime.utc(2023, 1, 8),
      ),
      lastMessage: 'Merci pour le partage 🔥',
      lastMessageAt: DateTime.now().subtract(const Duration(hours: 2)),
      unreadCount: 0,
    ),
    ChatConversationPreview(
      user: UserProfile(
        id: 'c4',
        username: 'Aiko Vibe',
        bio: 'Music & vibes',
        profilePicture: 'https://picsum.photos/seed/chat-4/200',
        coverImage: 'https://picsum.photos/seed/chat-cover-4/900/500',
        followersCount: 9800,
        likesCount: 450000,
        country: 'Japan',
        city: 'Tokyo',
        online: true,
        messagingPrivacy: MessagingPrivacy.public,
        achievements: ['Global trend'],
        subscriptionType: SubscriptionType.premium,
        createdAt: DateTime.utc(2022, 11, 3),
      ),
      lastMessage: 'Le live était incroyable !',
      lastMessageAt: DateTime.now().subtract(const Duration(hours: 5)),
      unreadCount: 0,
    ),
  ];

  /// Conversations triées de la plus récente à la plus ancienne.
  static List<ChatConversationPreview> sortedConversations() {
    final list = List<ChatConversationPreview>.from(conversations);
    list.sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
    return list;
  }

  /// Messagerie sécurisée — contacts possédant votre numéro.
  static List<UserProfile> secureOnlineContacts() {
    return conversations
        .where((c) => c.user.messagingPrivacy == MessagingPrivacy.secure)
        .map((c) => c.user)
        .toList();
  }

  /// Messagerie publique — abonnés (online + hors ligne pour l’anneau).
  static List<UserProfile> publicContacts() {
    return conversations
        .where((c) => c.user.messagingPrivacy == MessagingPrivacy.public)
        .map((c) => c.user)
        .toList();
  }

  /// Messagerie publique — abonnés en ligne uniquement.
  static List<UserProfile> publicOnlineSubscribers() {
    return publicContacts().where((u) => u.online).toList();
  }

  static List<ChatMessage> threadFor(String userId) {
    final now = DateTime.now();
    return [
      ChatMessage(
        id: '$userId-m1',
        text: 'Salut ! Tu es dispo pour Fusion ce soir ?',
        isMine: false,
        sentAt: now.subtract(const Duration(hours: 3)),
      ),
      ChatMessage(
        id: '$userId-m2',
        text: 'Oui, je serai là 👍',
        isMine: true,
        sentAt: now.subtract(const Duration(hours: 2, minutes: 45)),
      ),
      ChatMessage(
        id: '$userId-m3',
        text: 'Parfait, on se retrouve en live.',
        isMine: false,
        sentAt: now.subtract(const Duration(minutes: 20)),
      ),
    ];
  }
}
