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
  fusionLive,
}

enum MessageInvitationStatus {
  pending,
  accepted,
  declined,
  blocked,
  cancelled,
  expired,
}

class MessageInvitationTransitionException implements Exception {
  MessageInvitationTransitionException(this.message);
  final String message;

  @override
  String toString() => message;
}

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
    this.expiresAt,
    this.sessionId,
    this.demonstration = false,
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
  final DateTime? expiresAt;

  /// Session de direct associée, lorsque l’invitation Fusion Live est acceptée.
  String? sessionId;

  /// Donnée locale de démonstration, pas une livraison réelle.
  final bool demonstration;

  bool get isFusionLive => type == MessageInvitationType.fusionLive;

  bool get isClassicFusion => type == MessageInvitationType.fusion;

  /// Code Join dérivé du sender (convention Setup Phase 2) — pas un 2ᵉ modèle.
  /// Réservé à l’invitation Fusion classique.
  String? get fusionJoinCode {
    if (type != MessageInvitationType.fusion) return null;
    final id = senderId.trim();
    if (id.isEmpty) return null;
    return 'FUS-${id.toUpperCase()}';
  }

  String get fusionDisplayTitle {
    final t = preview.trim();
    if (t.isEmpty) return 'Invitation Fusion';
    return t;
  }
}

abstract class MessageInvitationRepository {
  List<MessageInvitation> pendingFor(String receiverId);
  List<MessageInvitation> allFor(String receiverId);
  Future<MessageInvitation> create(MessageInvitation invitation);
  Future<MessageInvitation> accept(String id);
  Future<MessageInvitation> decline(String id);
  Future<MessageInvitation> block(String id);
  Future<MessageInvitation> cancel(String id);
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
      MessageInvitation(
        id: 'inv-fusion-2',
        senderId: 'c2',
        senderName: 'OceanRae',
        senderAvatar: 'https://picsum.photos/seed/chat-2/200',
        receiverId: 'me',
        type: MessageInvitationType.fusion,
        preview: 'Fusion vidéo · design review',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
      ),
      MessageInvitation(
        id: 'inv-fusion-3',
        senderId: 'c3',
        senderName: 'Aiko Vibe',
        senderAvatar: 'https://picsum.photos/seed/chat-3/200',
        receiverId: 'me',
        type: MessageInvitationType.fusion,
        preview: 'Session vocale déjà traitée',
        status: MessageInvitationStatus.accepted,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        respondedAt: DateTime.now().subtract(const Duration(hours: 20)),
        demonstration: true,
      ),
      MessageInvitation(
        id: 'inv-fusion-live-demo',
        senderId: 'c1',
        senderName: 'SkyRift',
        senderAvatar: 'https://picsum.photos/seed/chat-1/200',
        receiverId: 'me',
        type: MessageInvitationType.fusionLive,
        preview: 'Fusion Live — démonstration locale',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        demonstration: true,
      ),
    ]);
  }

  @override
  List<MessageInvitation> pendingFor(String receiverId) {
    _sweepExpiry();
    return _items
        .where((i) =>
            i.receiverId == receiverId &&
            i.status == MessageInvitationStatus.pending)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  List<MessageInvitation> allFor(String receiverId) {
    _sweepExpiry();
    return _items.where((i) => i.receiverId == receiverId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  int pendingCount(String receiverId) => pendingFor(receiverId).length;

  @override
  Future<MessageInvitation> create(MessageInvitation invitation) async {
    _items.insert(0, invitation);
    notifyListeners();
    return invitation;
  }

  MessageInvitation _require(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    throw MessageInvitationTransitionException('Invitation introuvable.');
  }

  void _sweepExpiry() {
    final now = DateTime.now();
    for (final inv in _items) {
      final expiry = inv.expiresAt;
      if (inv.status != MessageInvitationStatus.pending || expiry == null) {
        continue;
      }
      if (!expiry.isAfter(now)) {
        inv.status = MessageInvitationStatus.expired;
        inv.respondedAt ??= now;
      }
    }
  }

  @override
  Future<MessageInvitation> accept(String id) async {
    final inv = _require(id);
    _sweepExpiry();
    if (inv.status == MessageInvitationStatus.accepted) return inv;
    if (inv.status != MessageInvitationStatus.pending) {
      throw MessageInvitationTransitionException(
        'Cette invitation ne peut plus être acceptée.',
      );
    }
    inv.status = MessageInvitationStatus.accepted;
    inv.respondedAt = DateTime.now();
    notifyListeners();
    return inv;
  }

  @override
  Future<MessageInvitation> decline(String id) async {
    final inv = _require(id);
    _sweepExpiry();
    if (inv.status == MessageInvitationStatus.declined) return inv;
    if (inv.status != MessageInvitationStatus.pending) {
      throw MessageInvitationTransitionException(
        'Cette invitation ne peut plus être refusée.',
      );
    }
    inv.status = MessageInvitationStatus.declined;
    inv.respondedAt = DateTime.now();
    notifyListeners();
    return inv;
  }

  @override
  Future<MessageInvitation> block(String id) async {
    final inv = _require(id);
    if (inv.status == MessageInvitationStatus.blocked) return inv;
    if (inv.status != MessageInvitationStatus.pending) {
      throw MessageInvitationTransitionException(
        'Cette invitation ne peut plus être bloquée.',
      );
    }
    inv.status = MessageInvitationStatus.blocked;
    inv.respondedAt = DateTime.now();
    notifyListeners();
    return inv;
  }

  @override
  Future<MessageInvitation> cancel(String id) async {
    final inv = _require(id);
    if (inv.status == MessageInvitationStatus.cancelled) return inv;
    if (inv.status != MessageInvitationStatus.pending) {
      throw MessageInvitationTransitionException(
        'Cette invitation ne peut plus être annulée.',
      );
    }
    inv.status = MessageInvitationStatus.cancelled;
    inv.respondedAt = DateTime.now();
    notifyListeners();
    return inv;
  }
}
