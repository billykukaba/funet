/// Garantit qu’une seule publication vidéo FUNET joue à la fois (hors LIVE).
class FunetFeedVideoCoordinator {
  FunetFeedVideoCoordinator._();

  static final FunetFeedVideoCoordinator instance = FunetFeedVideoCoordinator._();

  String? _activeId;
  final Map<String, void Function()> _pauseById = {};

  String? get activeId => _activeId;

  void register(String id, void Function() pause) {
    _pauseById[id] = pause;
  }

  void unregister(String id) {
    _pauseById.remove(id);
    if (_activeId == id) _activeId = null;
  }

  /// Demande la lecture exclusive pour [id]. Met les autres en pause.
  void claim(String id) {
    if (_activeId == id) return;
    final previous = _activeId;
    _activeId = id;
    if (previous != null) {
      _pauseById[previous]?.call();
    }
  }

  void release(String id) {
    if (_activeId == id) _activeId = null;
  }
}
