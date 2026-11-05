import 'package:flutter/foundation.dart';
import 'package:funet/core/messaging/messaging_models.dart';

/// État local d’une session Fusion Live.
///
/// Il n’y a pas de moteur de streaming dans FUNET. [live] n’est posé
/// que par [FunetFusionLiveSessions.confirmLive], jamais par l’ouverture
/// d’une page ni par l’acceptation d’une invitation.
enum FunetFusionLivePhase {
  preparation,
  connecting,
  live,
  ended,
  unavailable,
  error,
}

class FunetFusionLiveSession {
  FunetFusionLiveSession({
    required this.id,
    required this.invitationId,
    required this.hostName,
    this.demonstration = false,
    this.phase = FunetFusionLivePhase.preparation,
  });

  final String id;
  final String invitationId;
  final String hostName;
  final bool demonstration;
  FunetFusionLivePhase phase;
  String? errorMessage;

  bool get showsOnAir => phase == FunetFusionLivePhase.live;

  String get phaseLabel => switch (phase) {
        FunetFusionLivePhase.preparation => 'Préparation',
        FunetFusionLivePhase.connecting => 'Connexion en cours',
        FunetFusionLivePhase.live => 'EN DIRECT',
        FunetFusionLivePhase.ended => 'Terminé',
        FunetFusionLivePhase.unavailable => 'Indisponible',
        FunetFusionLivePhase.error => 'Erreur',
      };
}

/// Sessions Fusion Live de la session UI. Pas de synchronisation entre appareils.
class FunetFusionLiveSessions extends ChangeNotifier {
  FunetFusionLiveSessions._();

  static const minParticipants = 2;
  static const maxParticipants = 6;

  static final FunetFusionLiveSessions instance = FunetFusionLiveSessions._();

  final Map<String, FunetFusionLiveSession> _byId = {};
  final Map<String, String> _byInvitation = {};

  FunetFusionLiveSession? byId(String id) => _byId[id];

  FunetFusionLiveSession? forInvitation(String invitationId) {
    final id = _byInvitation[invitationId];
    if (id == null) return null;
    return _byId[id];
  }

  /// Retrouve ou crée l’unique session de cette invitation acceptée.
  FunetFusionLiveSession beginFromAccepted(MessageInvitation invitation) {
    if (!invitation.isFusionLive) {
      throw MessageInvitationTransitionException(
        'Cette invitation n’ouvre pas un Fusion Live.',
      );
    }
    if (invitation.status != MessageInvitationStatus.accepted) {
      throw MessageInvitationTransitionException(
        'Le Fusion Live ne démarre pas tant que l’invitation n’est pas acceptée.',
      );
    }
    final existing = forInvitation(invitation.id);
    if (existing != null) return existing;

    final session = FunetFusionLiveSession(
      id: 'live-${invitation.id}',
      invitationId: invitation.id,
      hostName: invitation.senderName,
      demonstration: invitation.demonstration,
    );
    _byId[session.id] = session;
    _byInvitation[invitation.id] = session.id;
    invitation.sessionId = session.id;
    notifyListeners();
    return session;
  }

  bool connect(String sessionId) =>
      _move(sessionId, from: FunetFusionLivePhase.preparation, to: FunetFusionLivePhase.connecting);

  /// Confirmation explicite. Aucun écran ne l’appelle tout seul.
  bool confirmLive(String sessionId) =>
      _move(sessionId, from: FunetFusionLivePhase.connecting, to: FunetFusionLivePhase.live);

  bool end(String sessionId) {
    final session = _byId[sessionId];
    if (session == null) return false;
    if (session.phase == FunetFusionLivePhase.ended) return true;
    if (session.phase == FunetFusionLivePhase.unavailable) return false;
    session.phase = FunetFusionLivePhase.ended;
    session.errorMessage = null;
    notifyListeners();
    return true;
  }

  bool fail(String sessionId, String message) {
    final session = _byId[sessionId];
    if (session == null) return false;
    if (session.phase == FunetFusionLivePhase.ended ||
        session.phase == FunetFusionLivePhase.unavailable) {
      return false;
    }
    session.phase = FunetFusionLivePhase.error;
    session.errorMessage = message;
    notifyListeners();
    return true;
  }

  bool markUnavailable(String sessionId) {
    final session = _byId[sessionId];
    if (session == null) return false;
    if (session.phase == FunetFusionLivePhase.ended) return false;
    session.phase = FunetFusionLivePhase.unavailable;
    notifyListeners();
    return true;
  }

  bool _move(
    String sessionId, {
    required FunetFusionLivePhase from,
    required FunetFusionLivePhase to,
  }) {
    final session = _byId[sessionId];
    if (session == null || session.phase != from) return false;
    session.phase = to;
    notifyListeners();
    return true;
  }

  @visibleForTesting
  void clearForTests() {
    _byId.clear();
    _byInvitation.clear();
    notifyListeners();
  }
}
