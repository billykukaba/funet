import 'package:funet/jarvis/knowledge/internal_knowledge.dart';
import 'package:funet/jarvis/knowledge/public_knowledge.dart';
import 'package:funet/jarvis/memory/memory_storage.dart';
import 'package:funet/jarvis/memory/system_memory.dart';
import 'package:funet/jarvis/memory/temporary_memory.dart';
import 'package:funet/jarvis/memory/user_memory.dart';
import 'package:funet/jarvis/security/memory_permission.dart';

/// Result of attempting to store a user preference permanently.
class UserMemoryWriteResult {
  const UserMemoryWriteResult({
    required this.requiresAuthorization,
    this.request,
    this.stored = false,
    this.message = '',
  });

  final bool requiresAuthorization;
  final MemoryPermissionRequest? request;
  final bool stored;
  final String message;
}

/// Facade over temporary / user / system memory + permission gate.
///
/// Privacy (Tome 0):
/// - no automatic PII collection
/// - no private conversation persistence
/// - permanent user prefs require explicit consent
/// - default storage never writes private data to disk
class MemoryManager {
  MemoryManager({
    TemporaryMemory? temporary,
    UserMemory? user,
    SystemMemory? system,
    MemoryStorage? storage,
    MemoryPermission? permission,
    PublicKnowledge? publicKnowledge,
    InternalKnowledge? internalKnowledge,
  })  : temporaryMemory = temporary ?? TemporaryMemory(),
        userMemory = user ?? UserMemory(),
        systemMemory = system ??
            SystemMemory(
              publicKnowledge: publicKnowledge,
              internalKnowledge: internalKnowledge,
            ),
        storage = storage ?? InMemoryMemoryStorage(),
        permission = permission ?? MemoryPermission();

  final TemporaryMemory temporaryMemory;
  final UserMemory userMemory;
  final SystemMemory systemMemory;
  final MemoryStorage storage;
  final MemoryPermission permission;

  /// Session-only scratch (API kept for Jarvis Core compatibility).
  Map<String, String> get temporary => temporaryMemory.snapshot;

  void putTemporary(String key, String value) {
    temporaryMemory.put(key, value);
  }

  String? getTemporary(String key) => temporaryMemory.get(key);

  void clearTemporary() {
    temporaryMemory.clear();
  }

  /// Ensures sensitive keys are never accepted into temporary memory.
  bool isForbiddenMemoryKey(String key) {
    const forbidden = {
      'password',
      'mot_de_passe',
      'otp',
      'token',
      'carte_bancaire',
      'voice_raw',
      'conversation_privee',
      'private_chat',
    };
    return forbidden.contains(key.toLowerCase());
  }

  bool tryPutTemporary(String key, String value) {
    if (isForbiddenMemoryKey(key)) return false;
    putTemporary(key, value);
    return true;
  }

  void rememberCommand({
    required String commandCode,
    required String target,
  }) {
    temporaryMemory.setLastCommand(commandCode);
    temporaryMemory.setLastTarget(target);
  }

  /// Requests authorization before any lasting user preference storage.
  UserMemoryWriteResult requestUserPreference({
    required String key,
    required String value,
  }) {
    if (isForbiddenMemoryKey(key)) {
      return const UserMemoryWriteResult(
        requiresAuthorization: false,
        stored: false,
        message: 'Cette donnée ne peut pas être mémorisée.',
      );
    }

    final request = permission.requestPermanentStore(
      key: key,
      value: value,
    );
    return UserMemoryWriteResult(
      requiresAuthorization: true,
      request: request,
      stored: false,
      message: request.prompt,
    );
  }

  /// After the user accepts [requestId], store in authorized user memory.
  /// Still does **not** persist privately to disk (storage rejects permanent writes).
  Future<UserMemoryWriteResult> confirmUserPreference(String requestId) async {
    final granted = permission.grant(requestId);
    if (granted == null ||
        granted.decision != MemoryPermissionDecision.granted) {
      return const UserMemoryWriteResult(
        requiresAuthorization: true,
        stored: false,
        message: 'Autorisation manquante.',
      );
    }

    userMemory.putAuthorized(granted.key, granted.value);
    // Policy: no real private persistence in this phase.
    await storage.writeUserPermanent(granted.key, granted.value);
    permission.clearPending(requestId);

    return UserMemoryWriteResult(
      requiresAuthorization: false,
      request: granted,
      stored: true,
      message:
          'Préférence autorisée en session. '
          'Aucun stockage privé permanent n\'a été créé.',
    );
  }

  Future<UserMemoryWriteResult> denyUserPreference(String requestId) async {
    final denied = permission.deny(requestId);
    permission.clearPending(requestId);
    return UserMemoryWriteResult(
      requiresAuthorization: false,
      request: denied,
      stored: false,
      message: 'D\'accord, je ne retiendrai pas cette information.',
    );
  }

  /// Deletes an authorized preference from user memory + storage shadow.
  Future<bool> deleteUserPreference(String key) async {
    userMemory.delete(key);
    permission.revokeKey(key);
    await storage.deleteUserPermanent(key);
    return true;
  }

  /// Droit à l'oubli immédiat (Tome 6) — efface prefs utilisateur + session.
  /// Ne touche pas à la connaissance système / publique.
  Future<void> forgetAllUserData() async {
    temporaryMemory.clear();
    userMemory.clear();
    permission.revokeAllUserGrants();
    await storage.clearTemporary();
    await storage.clearUserPermanent();
  }

  /// System / internal access gate for tests & Core hooks.
  String? readSystemTopic(String topic) {
    if (!permission.canAccess(MemoryAccessScope.systemInternal) &&
        systemMemory.tryReadTopic(topic) == null &&
        _looksInternal(topic)) {
      return null;
    }
    return systemMemory.tryReadTopic(topic);
  }

  String denyInternalAccess() => systemMemory.denyInternal();

  bool _looksInternal(String topic) {
    final n = topic.toLowerCase();
    return n.contains('architecture') ||
        n.contains('tome_5') ||
        n.contains('bible_interne') ||
        n.contains('agents');
  }

  /// Legacy placeholder — always no-ops real persistence; use [requestUserPreference].
  Future<void> saveUserPreference(
    String userId,
    String key,
    String value,
  ) async {
    // Intentionally does not persist: call requestUserPreference + confirm.
  }
}
