import 'package:flutter/foundation.dart';

/// In-memory mock state so setting toggles/choices feel real in the UI.
class FunetSettingsStore extends ChangeNotifier {
  FunetSettingsStore._();
  static final FunetSettingsStore instance = FunetSettingsStore._();

  final Map<String, bool> _toggles = {};
  final Map<String, String> _choices = {};

  bool toggle(String key, {bool defaultValue = false}) {
    return _toggles.putIfAbsent(key, () => defaultValue);
  }

  void setToggle(String key, bool value) {
    _toggles[key] = value;
    notifyListeners();
  }

  String choice(String key, {String defaultValue = ''}) {
    return _choices.putIfAbsent(key, () => defaultValue);
  }

  void setChoice(String key, String value) {
    _choices[key] = value;
    notifyListeners();
  }
}
