import 'package:flutter/widgets.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/data/profile_mock_data.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/message_action_service.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/messaging/send_animation/funet_global_send_animation.dart';
import 'package:funet/core/models/user_profile.dart';

/// Résultat d’un envoi outbound (Chat UI ou JARVIS).
class FunetOutboundSendResult {
  const FunetOutboundSendResult({
    required this.ok,
    required this.messageId,
    required this.peer,
    required this.text,
    this.flightId,
    this.errorLabel,
    this.duplicate = false,
  });

  final bool ok;
  final String messageId;
  final UserProfile peer;
  final String text;
  final String? flightId;
  final String? errorLabel;
  final bool duplicate;
}

/// Store réactif des messages envoyés (JARVIS hors conversation ouverte).
class FunetOutboundMessageStore extends ChangeNotifier {
  FunetOutboundMessageStore._();
  static final instance = FunetOutboundMessageStore._();

  final Map<String, List<FunetChatMessage>> _byPeer = {};
  final Set<String> _recentFingerprints = {};

  List<FunetChatMessage> messagesFor(String peerId) =>
      List.unmodifiable(_byPeer[peerId] ?? const []);

  void append(String peerId, FunetChatMessage message) {
    final list = _byPeer.putIfAbsent(peerId, () => []);
    if (list.any((m) => m.id == message.id)) return;
    list.add(message);
    notifyListeners();
  }

  void updateStatus(String peerId, String messageId, FunetMessageStatus status) {
    final list = _byPeer[peerId];
    if (list == null) return;
    final i = list.indexWhere((m) => m.id == messageId);
    if (i < 0) return;
    list[i].status = status;
    notifyListeners();
  }

  bool claimFingerprint(String fingerprint) {
    if (_recentFingerprints.contains(fingerprint)) return false;
    _recentFingerprints.add(fingerprint);
    // Fenêtre anti-doublon ~2.5 s.
    Future<void>.delayed(const Duration(milliseconds: 2500), () {
      _recentFingerprints.remove(fingerprint);
    });
    return true;
  }
}

/// Envoi unique — animation visuelle + confirmation réelle (pas de faux « Envoyé »).
class FunetOutboundChatService {
  FunetOutboundChatService._();
  static final instance = FunetOutboundChatService._();

  final _actions = MessageActionService.instance;
  final _store = FunetOutboundMessageStore.instance;

  /// Pour tests / simulation hors-ligne (jamais un faux succès).
  bool simulateOffline = false;

  /// Résout un destinataire par nom approximatif (Billy, SkyRift…).
  UserProfile? resolvePeer(String? nameOrId) {
    if (nameOrId == null || nameOrId.trim().isEmpty) return null;
    final q = nameOrId.trim().toLowerCase();

    bool matches(UserProfile u) {
      final dn = u.displayName.toLowerCase();
      final un = u.username.toLowerCase();
      final first = dn.split(RegExp(r'[\s.]+')).first;
      return u.id.toLowerCase() == q ||
          un == q ||
          dn == q ||
          un.contains(q) ||
          dn.contains(q) ||
          first == q;
    }

    for (final c in ChatMockData.conversations) {
      if (matches(c.user)) return c.user;
    }

    final byHandle = ProfileMockData.userForUsername(nameOrId);
    if (byHandle != null) return byHandle;

    // Profils ranking / créateurs (ex. Billy).
    for (final name in const [
      'Billy K.',
      'billy',
      'SkyRift',
      'OceanRae',
      'Neville',
      'Aiko Vibe',
    ]) {
      final u = ProfileMockData.userForUsername(name);
      if (u != null && matches(u)) return u;
      if (u != null && name.toLowerCase().contains(q)) return u;
    }
    return null;
  }

  /// Envoi immédiat + animation. Ne bloque pas sur la fin du vol.
  Future<FunetOutboundSendResult> sendToPeer({
    required UserProfile peer,
    required String text,
    BuildContext? context,
    Offset? animationOrigin,
    String? requestId,
    bool playAnimation = true,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return FunetOutboundSendResult(
        ok: false,
        messageId: '',
        peer: peer,
        text: trimmed,
        errorLabel: 'Message vide',
      );
    }

    final fingerprint =
        requestId ?? '${peer.id}|${trimmed.toLowerCase()}|${DateTime.now().millisecondsSinceEpoch ~/ 2000}';
    if (!_store.claimFingerprint(fingerprint)) {
      return FunetOutboundSendResult(
        ok: true,
        messageId: '',
        peer: peer,
        text: trimmed,
        duplicate: true,
      );
    }

    String? flightId;

    final prepared = await _actions.sendTextMessage(
      conversationId: peer.id,
      text: trimmed,
    );

    final id = 'out-${DateTime.now().microsecondsSinceEpoch}';
    final msg = FunetChatMessage(
      id: id,
      text: trimmed,
      isMine: true,
      sentAt: DateTime.now(),
      type: FunetMessageType.text,
      status: FunetMessageStatus.sending,
    );
    _store.append(peer.id, msg);

    if (!prepared.ok || simulateOffline) {
      msg.status = FunetMessageStatus.failed;
      _store.updateStatus(peer.id, id, FunetMessageStatus.failed);
      return FunetOutboundSendResult(
        ok: false,
        messageId: id,
        peer: peer,
        text: trimmed,
        errorLabel: 'Échec de l\'envoi',
      );
    }

    // Confirmation réelle → puis avion (jamais avant succès).
    if (playAnimation) {
      Size? screen;
      if (context != null && context.mounted) {
        screen = MediaQuery.sizeOf(context);
      }
      flightId = FunetGlobalSendAnimationController.instance.play(
        origin: animationOrigin ??
            FunetGlobalSendAnimationController.instance.registeredComposerOrigin,
        screenSize: screen,
      );
    }

    await Future<void>.delayed(const Duration(milliseconds: 280));
    msg.status = FunetMessageStatus.sent;
    _store.updateStatus(peer.id, id, FunetMessageStatus.sent);

    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (msg.status == FunetMessageStatus.sent) {
      msg.status = FunetMessageStatus.delivered;
      _store.updateStatus(peer.id, id, FunetMessageStatus.delivered);
    }

    return FunetOutboundSendResult(
      ok: true,
      messageId: id,
      peer: peer,
      text: trimmed,
      flightId: flightId,
    );
  }

  Future<FunetOutboundSendResult> sendByRecipientName({
    required String recipient,
    required String text,
    BuildContext? context,
    Offset? animationOrigin,
    String? requestId,
  }) async {
    final peer = resolvePeer(recipient);
    if (peer == null) {
      return FunetOutboundSendResult(
        ok: false,
        messageId: '',
        peer: UserProfile(
          id: 'unknown',
          username: recipient,
          bio: '',
          profilePicture: '',
          coverImage: '',
          followersCount: 0,
          likesCount: 0,
          country: '',
          city: '',
          online: false,
          messagingPrivacy: MessagingPrivacy.public,
          achievements: const [],
          subscriptionType: SubscriptionType.free,
          createdAt: DateTime.now(),
        ),
        text: text,
        errorLabel: 'Destinataire introuvable',
      );
    }
    return sendToPeer(
      peer: peer,
      text: text,
      context: context,
      animationOrigin: animationOrigin,
      requestId: requestId,
    );
  }
}
