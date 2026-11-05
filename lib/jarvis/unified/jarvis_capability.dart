/// Internal capability identifiers — not shown as separate assistants to users.
enum JarvisCapability {
  memory,
  voice,
  creator,
  fusion,
  social,
  vision,
  chat,
  discover,
  safety,
  translation,
  goal,
  learning,
  navigation,
}

extension JarvisCapabilityMeta on JarvisCapability {
  /// True when a dedicated engine exists under `lib/jarvis/` today.
  bool get isImplemented {
    switch (this) {
      case JarvisCapability.memory:
      case JarvisCapability.voice:
      case JarvisCapability.creator:
      case JarvisCapability.fusion:
      case JarvisCapability.social:
      case JarvisCapability.vision:
      case JarvisCapability.chat:
      case JarvisCapability.discover:
      case JarvisCapability.safety:
      case JarvisCapability.navigation:
        return true;
      case JarvisCapability.translation:
      case JarvisCapability.goal:
      case JarvisCapability.learning:
        return false;
    }
  }

  String get internalCode {
    switch (this) {
      case JarvisCapability.memory:
        return 'MEMORY';
      case JarvisCapability.voice:
        return 'VOICE';
      case JarvisCapability.creator:
        return 'CREATOR';
      case JarvisCapability.fusion:
        return 'FUSION';
      case JarvisCapability.social:
        return 'SOCIAL';
      case JarvisCapability.vision:
        return 'VISION';
      case JarvisCapability.chat:
        return 'CHAT';
      case JarvisCapability.discover:
        return 'DISCOVER';
      case JarvisCapability.safety:
        return 'SAFETY';
      case JarvisCapability.translation:
        return 'TRANSLATION';
      case JarvisCapability.goal:
        return 'GOAL';
      case JarvisCapability.learning:
        return 'LEARNING';
      case JarvisCapability.navigation:
        return 'NAVIGATION';
    }
  }
}
