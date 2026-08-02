/// Permission gate for permanent / sensitive memory (Tome 0).
enum MemoryAccessScope {
  temporary,
  userPreference,
  systemPublic,
  systemInternal,
}

enum MemoryPermissionDecision {
  /// Waiting for explicit user consent before any permanent store.
  pendingAuthorization,

  /// User granted consent for this preference key (in-session authorized map).
  granted,

  /// User denied, or policy forbids the operation.
  denied,
}

class MemoryPermissionRequest {
  const MemoryPermissionRequest({
    required this.id,
    required this.key,
    required this.value,
    required this.prompt,
    this.decision = MemoryPermissionDecision.pendingAuthorization,
  });

  final String id;
  final String key;
  final String value;
  final String prompt;
  final MemoryPermissionDecision decision;

  MemoryPermissionRequest copyWith({
    MemoryPermissionDecision? decision,
  }) {
    return MemoryPermissionRequest(
      id: id,
      key: key,
      value: value,
      prompt: prompt,
      decision: decision ?? this.decision,
    );
  }
}

/// Controls consent, access, and deletion for memory layers.
class MemoryPermission {
  MemoryPermission();

  final Map<String, MemoryPermissionRequest> _pending = {};
  final Set<String> _grantedKeys = {};
  int _seq = 0;

  Map<String, MemoryPermissionRequest> get pending =>
      Map.unmodifiable(_pending);

  bool isKeyGranted(String key) => _grantedKeys.contains(key);

  /// Always requires authorization before permanent user preference storage.
  MemoryPermissionRequest requestPermanentStore({
    required String key,
    required String value,
    String? customPrompt,
  }) {
    final id = 'mem_req_${++_seq}';
    final prompt = customPrompt ??
        'Souhaitez-vous que je retienne durablement « $key » ? '
            'Rien n\'est enregistré sans votre accord.';
    final request = MemoryPermissionRequest(
      id: id,
      key: key,
      value: value,
      prompt: prompt,
    );
    _pending[id] = request;
    return request;
  }

  MemoryPermissionRequest? grant(String requestId) {
    final current = _pending[requestId];
    if (current == null) return null;
    final granted = current.copyWith(
      decision: MemoryPermissionDecision.granted,
    );
    _pending[requestId] = granted;
    _grantedKeys.add(granted.key);
    return granted;
  }

  MemoryPermissionRequest? deny(String requestId) {
    final current = _pending[requestId];
    if (current == null) return null;
    final denied = current.copyWith(
      decision: MemoryPermissionDecision.denied,
    );
    _pending[requestId] = denied;
    _grantedKeys.remove(denied.key);
    return denied;
  }

  void clearPending(String requestId) => _pending.remove(requestId);

  bool canAccess(MemoryAccessScope scope) {
    switch (scope) {
      case MemoryAccessScope.temporary:
      case MemoryAccessScope.systemPublic:
        return true;
      case MemoryAccessScope.userPreference:
        return true; // reading authorized prefs only; writes need grant
      case MemoryAccessScope.systemInternal:
        return false;
    }
  }

  bool canWriteUserPreference(String key) => isKeyGranted(key);

  /// Forget a previously authorized preference key.
  void revokeKey(String key) {
    _grantedKeys.remove(key);
    _pending.removeWhere((_, r) => r.key == key);
  }

  /// Clears all user grants and pending consent requests (right to be forgotten).
  void revokeAllUserGrants() {
    _grantedKeys.clear();
    _pending.clear();
  }
}
