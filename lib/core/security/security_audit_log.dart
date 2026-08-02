/// Journal de sécurité — jamais affiché à l’utilisateur.
library;

enum SecurityEventKind {
  rapidLikes,
  rapidViews,
  duplicateAction,
  unauthorized,
  premiumInvalid,
  spam,
  uploadRejected,
  rateLimited,
  suspicious,
}

class SecurityEvent {
  SecurityEvent({
    required this.kind,
    required this.userId,
    required this.summary,
    this.metadata = const {},
    DateTime? at,
  }) : at = at ?? DateTime.now();

  final SecurityEventKind kind;
  final String userId;
  final String summary;
  final Map<String, String> metadata;
  final DateTime at;
}

abstract class SecurityAuditLog {
  void record(SecurityEvent event);
  List<SecurityEvent> recent({int limit = 50});
}

class LocalSecurityAuditLog implements SecurityAuditLog {
  LocalSecurityAuditLog._();
  static final LocalSecurityAuditLog instance = LocalSecurityAuditLog._();

  final List<SecurityEvent> _events = [];
  static const _max = 200;

  @override
  void record(SecurityEvent event) {
    // Jamais de mots de passe / tokens / données bancaires.
    _events.insert(0, event);
    if (_events.length > _max) {
      _events.removeRange(_max, _events.length);
    }
  }

  @override
  List<SecurityEvent> recent({int limit = 50}) =>
      _events.take(limit).toList(growable: false);
}
