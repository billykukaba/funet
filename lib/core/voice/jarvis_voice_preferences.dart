import 'package:flutter/foundation.dart';

/// Préférences vocales Jarvis (locales à la session app).
enum JarvisVoiceReplyPreference {
  /// Toujours lire les réponses à voix haute.
  always,

  /// Lire uniquement après une question vocale (défaut).
  afterVoiceOnly,

  /// Jamais automatiquement.
  never,
}

enum JarvisAssistantMode {
  rapide,
  assistant,
  expert,
  createur,
  protecteur,
}

/// Store léger en mémoire — pas de sync multi-appareils.
class JarvisVoicePreferences extends ChangeNotifier {
  JarvisVoicePreferences._();
  static final JarvisVoicePreferences instance = JarvisVoicePreferences._();

  JarvisVoiceReplyPreference replyPreference =
      JarvisVoiceReplyPreference.afterVoiceOnly;
  JarvisAssistantMode mode = JarvisAssistantMode.assistant;
  double volume = 1;
  double speechRate = 0.52;
  String language = 'fr-FR';
  bool allowBargeIn = true;
  bool backgroundPlayback = false;
  bool memoryEnabled = true;
  final Map<String, String> memories = {
    'langue': 'français',
    'style': 'clair et direct',
  };

  void setReplyPreference(JarvisVoiceReplyPreference value) {
    replyPreference = value;
    notifyListeners();
  }

  void setMemoryEnabled(bool value) {
    memoryEnabled = value;
    notifyListeners();
  }

  void setMode(JarvisAssistantMode value) {
    mode = value;
    notifyListeners();
  }

  bool shouldAutoSpeak({required bool userSpoke}) {
    switch (replyPreference) {
      case JarvisVoiceReplyPreference.always:
        return true;
      case JarvisVoiceReplyPreference.afterVoiceOnly:
        return userSpoke;
      case JarvisVoiceReplyPreference.never:
        return false;
    }
  }

  void clearMemory() {
    memories.clear();
    notifyListeners();
  }

  void removeMemory(String key) {
    memories.remove(key);
    notifyListeners();
  }

  void upsertMemory(String key, String value) {
    memories[key] = value;
    notifyListeners();
  }
}
