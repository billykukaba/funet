/// Internal capability identifiers — not shown as separate assistants to users.
enum OmniCapability {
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

extension OmniCapabilityMeta on OmniCapability {
  /// True when a dedicated engine exists under `lib/omni/` today.
  bool get isImplemented {
    switch (this) {
      case OmniCapability.memory:
      case OmniCapability.voice:
      case OmniCapability.creator:
      case OmniCapability.fusion:
      case OmniCapability.social:
      case OmniCapability.vision:
      case OmniCapability.chat:
      case OmniCapability.discover:
      case OmniCapability.safety:
      case OmniCapability.navigation:
        return true;
      case OmniCapability.translation:
      case OmniCapability.goal:
      case OmniCapability.learning:
        return false;
    }
  }

  String get internalCode {
    switch (this) {
      case OmniCapability.memory:
        return 'MEMORY';
      case OmniCapability.voice:
        return 'VOICE';
      case OmniCapability.creator:
        return 'CREATOR';
      case OmniCapability.fusion:
        return 'FUSION';
      case OmniCapability.social:
        return 'SOCIAL';
      case OmniCapability.vision:
        return 'VISION';
      case OmniCapability.chat:
        return 'CHAT';
      case OmniCapability.discover:
        return 'DISCOVER';
      case OmniCapability.safety:
        return 'SAFETY';
      case OmniCapability.translation:
        return 'TRANSLATION';
      case OmniCapability.goal:
        return 'GOAL';
      case OmniCapability.learning:
        return 'LEARNING';
      case OmniCapability.navigation:
        return 'NAVIGATION';
    }
  }
}
