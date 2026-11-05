import 'package:flutter/foundation.dart';

/// Préférences vocales Omni (locales à la session app).
enum OmniVoiceReplyPreference {
  /// Toujours lire les réponses à voix haute.
  always,

  /// Lire uniquement après une question vocale (défaut).
  afterVoiceOnly,

  /// Jamais automatiquement.
  never,
}

enum OmniAssistantMode {
  rapide,
  assistant,
  expert,
  createur,
  protecteur,
}

/// Store léger en mémoire — pas de sync multi-appareils.
class OmniVoicePreferences extends ChangeNotifier {
  OmniVoicePreferences._();
  static final OmniVoicePreferences instance = OmniVoicePreferences._();

  OmniVoiceReplyPreference replyPreference =
      OmniVoiceReplyPreference.afterVoiceOnly;
  OmniAssistantMode mode = OmniAssistantMode.assistant;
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

  void setReplyPreference(OmniVoiceReplyPreference value) {
    replyPreference = value;
    notifyListeners();
  }

  void setMemoryEnabled(bool value) {
    memoryEnabled = value;
    notifyListeners();
  }

  void setMode(OmniAssistantMode value) {
    mode = value;
    notifyListeners();
  }

  bool shouldAutoSpeak({required bool userSpoke}) {
    switch (replyPreference) {
      case OmniVoiceReplyPreference.always:
        return true;
      case OmniVoiceReplyPreference.afterVoiceOnly:
        return userSpoke;
      case OmniVoiceReplyPreference.never:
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
