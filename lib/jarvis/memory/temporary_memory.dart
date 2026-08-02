/// Session-only scratch memory — cleared when the session ends.
/// Never used for permanent personal data.
class TemporaryMemory {
  final Map<String, String> _entries = {};

  Map<String, String> get snapshot => Map.unmodifiable(_entries);

  void put(String key, String value) => _entries[key] = value;

  String? get(String key) => _entries[key];

  bool contains(String key) => _entries.containsKey(key);

  void remove(String key) => _entries.remove(key);

  void clear() => _entries.clear();

  /// Recent command / entity helpers used by Context Analyzer.
  void setLastCommand(String commandCode) => put('last_command', commandCode);

  void setLastTarget(String target) => put('last_target', target);

  String? get lastCommand => get('last_command');

  String? get lastTarget => get('last_target');
}
