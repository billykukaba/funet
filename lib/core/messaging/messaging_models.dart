import 'package:flutter/foundation.dart';
import 'package:funet/core/models/user_profile.dart';

/// Confidentialité du profil — indépendante du mode de messagerie.
enum AccountPrivacyMode { public, private }

/// Mode de messagerie exclusif (un seul actif).
enum MessagingPrivacyMode { public, secure }

enum InvitationAllowFrom {
  everyone,
  followers,
  verifiedOnly,
  contactsOnly,
  nobody,
}

enum ConversationStatus {
  pendingInvitation,
  accepted,
  declined,
  blocked,
  archived,
}

enum FunetMessageStatus {
  preparing,
  sending,
  sent,
  delivered,
  read,
  failed,
  edited,
  deleted,
  scheduled,
}

enum FunetMessageType {
  text,
  voice,
  image,
  video,
  link,
  file,
  system,
}

class MessagingSettings {
  MessagingSettings({
    required this.userId,
    this.mode = MessagingPrivacyMode.public,
    this.accountPrivacy = AccountPrivacyMode.public,
    this.allowInvitationsFrom = InvitationAllowFrom.everyone,
    this.readReceipts = true,
    this.typingIndicators = true,
    this.voiceMessages = true,
    this.callsAllowedFrom = InvitationAllowFrom.followers,
  });

  final String userId;
  MessagingPrivacyMode mode;
  AccountPrivacyMode accountPrivacy;
  InvitationAllowFrom allowInvitationsFrom;
  bool readReceipts;
  bool typingIndicators;
  bool voiceMessages;
  InvitationAllowFrom callsAllowedFrom;

  /// Garantit l’exclusivité des modes (jamais public + secure simultanés).
  void setMode(MessagingPrivacyMode next) {
    mode = next;
  }

  bool get isPublicMessaging => mode == MessagingPrivacyMode.public;
  bool get isSecureMessaging => mode == MessagingPrivacyMode.secure;

  /// Alignement avec l’enum historique [MessagingPrivacy] sur UserProfile.
  MessagingPrivacy toLegacyPrivacy() {
    return mode == MessagingPrivacyMode.secure
        ? MessagingPrivacy.secure
        : MessagingPrivacy.public;
  }
}

abstract class MessagingSettingsRepository {
  MessagingSettings get(String userId);
  Future<void> save(MessagingSettings settings);
}

class LocalMessagingSettingsRepository extends MessagingSettingsRepository {
  LocalMessagingSettingsRepository._();
  static final LocalMessagingSettingsRepository instance =
      LocalMessagingSettingsRepository._();

  final Map<String, MessagingSettings> _map = {};

  @override
  MessagingSettings get(String userId) {
    return _map.putIfAbsent(
      userId,
      () => MessagingSettings(userId: userId),
    );
  }

  @override
  Future<void> save(MessagingSettings settings) async {
    _map[settings.userId] = settings;
  }
}

enum MessageInvitationType {
  message,
  followRequest,
  friendship,
  fusion,
}

enum MessageInvitationStatus { pending, accepted, declined, blocked }

class MessageInvitation {
  MessageInvitation({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderAvatar,
    required this.receiverId,
    required this.type,
    required this.preview,
    this.firstMessageIsVoice = false,
    this.voiceDuration = Duration.zero,
    this.status = MessageInvitationStatus.pending,
    DateTime? createdAt,
    this.respondedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String senderId;
  final String senderName;
  final String senderAvatar;
  final String receiverId;
  final MessageInvitationType type;
  final String preview;
  final bool firstMessageIsVoice;
  final Duration voiceDuration;
  MessageInvitationStatus status;
  final DateTime createdAt;
  DateTime? respondedAt;
}

abstract class MessageInvitationRepository {
  List<MessageInvitation> pendingFor(String receiverId);
  List<MessageInvitation> allFor(String receiverId);
  Future<MessageInvitation> create(MessageInvitation invitation);
  Future<MessageInvitation> accept(String id);
  Future<MessageInvitation> decline(String id);
  Future<MessageInvitation> block(String id);
  int pendingCount(String receiverId);
}

/// Store local mock — les invitations n’apparaissent JAMAIS dans Chat.
class LocalMessageInvitationRepository extends ChangeNotifier
    implements MessageInvitationRepository {
  LocalMessageInvitationRepository._() {
    _seed();
  }
  static final LocalMessageInvitationRepository instance =
      LocalMessageInvitationRepository._();

  final List<MessageInvitation> _items = [];

  void _seed() {
    if (_items.isNotEmpty) return;
    _items.addAll([
      MessageInvitation(
        id: 'inv-msg-1',
        senderId: 'stranger-1',
        senderName: 'Kai Zen',
        senderAvatar: 'https://picsum.photos/seed/inv1/200',
        receiverId: 'me',
        type: MessageInvitationType.message,
        preview: 'Salut ! J’ai vu ton Flow, on peut échanger ?',
      ),
      MessageInvitation(
        id: 'inv-msg-2',
        senderId: 'stranger-2',
        senderName: 'Mila Craft',
        senderAvatar: 'https://picsum.photos/seed/inv2/200',
        receiverId: 'me',
        type: MessageInvitationType.message,
        preview: 'Message vocal de présentation',
        firstMessageIsVoice: true,
        voiceDuration: const Duration(seconds: 14),
      ),
      MessageInvitation(
        id: 'inv-follow-1',
        senderId: 'priv-1',
        senderName: 'NovaPulse',
        senderAvatar: 'https://picsum.photos/seed/inv3/200',
        receiverId: 'me',
        type: MessageInvitationType.followRequest,
        preview: 'Souhaite s’abonner à votre compte privé',
      ),
      MessageInvitation(
        id: 'inv-fusion-1',
        senderId: 'c1',
        senderName: 'SkyRift',
        senderAvatar: 'https://picsum.photos/seed/chat-1/200',
        receiverId: 'me',
        type: MessageInvitationType.fusion,
        preview: 'Vous invite en Fusion ce soir',
      ),
    ]);
  }

  @override
  List<MessageInvitation> pendingFor(String receiverId) => _items
      .where((i) =>
          i.receiverId == receiverId &&
          i.status == MessageInvitationStatus.pending)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  List<MessageInvitation> allFor(String receiverId) =>
      _items.where((i) => i.receiverId == receiverId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  int pendingCount(String receiverId) => pendingFor(receiverId).length;

  @override
  Future<MessageInvitation> create(MessageInvitation invitation) async {
    _items.insert(0, invitation);
    notifyListeners();
    return invitation;
  }

  MessageInvitation _require(String id) {
    return _items.firstWhere((i) => i.id == id);
  }

  @override
  Future<MessageInvitation> accept(String id) async {
    final inv = _require(id);
    inv.status = MessageInvitationStatus.accepted;
    inv.respondedAt = DateTime.now();
    notifyListeners();
    return inv;
  }

  @override
  Future<MessageInvitation> decline(String id) async {
    final inv = _require(id);
    inv.status = MessageInvitationStatus.declined;
    inv.respondedAt = DateTime.now();
    notifyListeners();
    return inv;
  }

  @override
  Future<MessageInvitation> block(String id) async {
    final inv = _require(id);
    inv.status = MessageInvitationStatus.blocked;
    inv.respondedAt = DateTime.now();
    notifyListeners();
    return inv;
  }
}
