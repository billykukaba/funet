/// Journal de sécurité — événements d’intégrité (jamais affiché à l’utilisateur).
library;

enum SecurityEventKind {
  rapidLikes,
  repeatedViews,
  rateLimited,
  unauthorized,
  invalidPremium,
  spamSuspected,
  reportFiled,
  uploadRejected,
  messageFlood,
  negativeCounterRejected,
}

class SecurityEvent {
  SecurityEvent({
    required this.kind,
    required this.message,
    this.userId,
    this.contentId,
    DateTime? at,
  }) : at = at ?? DateTime.now();

  final SecurityEventKind kind;
  final String message;
  final String? userId;
  final String? contentId;
  final DateTime at;
}

class FunetSecurityLog {
  FunetSecurityLog._();
  static final FunetSecurityLog instance = FunetSecurityLog._();

  final List<SecurityEvent> _events = [];
  static const _max = 500;

  void record(SecurityEvent event) {
    _events.insert(0, event);
    if (_events.length > _max) {
      _events.removeRange(_max, _events.length);
    }
  }

  /// Lecture interne / tests uniquement — jamais exposé dans l’UI produit.
  List<SecurityEvent> recent({int limit = 50}) =>
      _events.take(limit).toList(growable: false);

  int countOf(SecurityEventKind kind) =>
      _events.where((e) => e.kind == kind).length;
}
