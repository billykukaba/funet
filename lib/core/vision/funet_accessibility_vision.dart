import 'package:flutter/foundation.dart';

/// Accessibilité FUNET — préparée sans jargon technique visible en UI.
enum FunetAccessibilityAid {
  captions,
  audioDescription,
  speakScreen,
}

@immutable
class FunetAccessibilityPreferences {
  const FunetAccessibilityPreferences({
    this.captionsEnabled = false,
    this.audioDescriptionEnabled = false,
    this.speakScreenEnabled = false,
    this.reduceMotion = false,
    this.highContrast = false,
  });

  final bool captionsEnabled;
  final bool audioDescriptionEnabled;
  final bool speakScreenEnabled;
  final bool reduceMotion;
  final bool highContrast;

  FunetAccessibilityPreferences copyWith({
    bool? captionsEnabled,
    bool? audioDescriptionEnabled,
    bool? speakScreenEnabled,
    bool? reduceMotion,
    bool? highContrast,
  }) {
    return FunetAccessibilityPreferences(
      captionsEnabled: captionsEnabled ?? this.captionsEnabled,
      audioDescriptionEnabled:
          audioDescriptionEnabled ?? this.audioDescriptionEnabled,
      speakScreenEnabled: speakScreenEnabled ?? this.speakScreenEnabled,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      highContrast: highContrast ?? this.highContrast,
    );
  }
}

/// Contrats futurs (Speech / sous-titres) — no-op pour l’instant.
abstract class FunetAccessibilityServices {
  Future<void> speak(String text);
  Future<String?> captionsForMedia(String mediaId);
  Future<String?> audioDescriptionFor(String contentId);
}

class LocalFunetAccessibilityServices implements FunetAccessibilityServices {
  const LocalFunetAccessibilityServices();

  @override
  Future<void> speak(String text) async {
    // Extension TTS / VoiceOver — silencieux jusqu’à branchement.
  }

  @override
  Future<String?> captionsForMedia(String mediaId) async => null;

  @override
  Future<String?> audioDescriptionFor(String contentId) async => null;
}
