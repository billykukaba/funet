/// Storage backend for memory layers.
///
/// Foundation policy (Tome 0):
/// - temporary → in-memory only
/// - user permanent → **disabled** (no real private persistence)
/// - system → in-memory public rules only
abstract class MemoryStorage {
  Future<void> writeTemporary(String key, String value);
  Future<String?> readTemporary(String key);
  Future<void> clearTemporary();

  /// Permanent user writes are blocked unless a future consented store is enabled.
  Future<bool> writeUserPermanent(String key, String value);

  Future<String?> readUserPermanent(String key);
  Future<bool> deleteUserPermanent(String key);
  Future<void> clearUserPermanent();
}

/// Default storage: session RAM only — never creates private files/databases.
class InMemoryMemoryStorage implements MemoryStorage {
  final Map<String, String> _temporary = {};
  final Map<String, String> _userShadow = {};

  /// When false (default), [writeUserPermanent] refuses all writes.
  final bool allowUserPermanentWrites;

  InMemoryMemoryStorage({this.allowUserPermanentWrites = false});

  @override
  Future<void> writeTemporary(String key, String value) async {
    _temporary[key] = value;
  }

  @override
  Future<String?> readTemporary(String key) async => _temporary[key];

  @override
  Future<void> clearTemporary() async => _temporary.clear();

  @override
  Future<bool> writeUserPermanent(String key, String value) async {
    if (!allowUserPermanentWrites) {
      // No real private persistence in this phase.
      return false;
    }
    _userShadow[key] = value;
    return true;
  }

  @override
  Future<String?> readUserPermanent(String key) async {
    if (!allowUserPermanentWrites) return null;
    return _userShadow[key];
  }

  @override
  Future<bool> deleteUserPermanent(String key) async {
    return _userShadow.remove(key) != null;
  }

  @override
  Future<void> clearUserPermanent() async => _userShadow.clear();
}
