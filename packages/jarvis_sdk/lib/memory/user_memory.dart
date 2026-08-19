/// Authorized user preferences only — never auto-collected.
///
/// Entries are held in-process after explicit consent.
/// [MemoryStorage] does **not** write them to disk in this foundation.
class UserMemory {
  final Map<String, String> _preferences = {};

  Map<String, String> get preferences => Map.unmodifiable(_preferences);

  String? get(String key) => _preferences[key];

  bool contains(String key) => _preferences.containsKey(key);

  /// Call only after [MemoryPermission] granted consent.
  void putAuthorized(String key, String value) {
    _preferences[key] = value;
  }

  void delete(String key) => _preferences.remove(key);

  void clear() => _preferences.clear();

  String? get preferredLanguage => get('preferred_language');
}
