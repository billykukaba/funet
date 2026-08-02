import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Haptics FUNET — retours tactiles préparés pour mobile (no-op sur Web).
abstract final class FunetHaptics {
  static bool get _supported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android;
  }

  static void light() {
    if (!_supported) return;
    HapticFeedback.lightImpact();
  }

  static void medium() {
    if (!_supported) return;
    HapticFeedback.mediumImpact();
  }

  static void heavy() {
    if (!_supported) return;
    HapticFeedback.heavyImpact();
  }

  static void selection() {
    if (!_supported) return;
    HapticFeedback.selectionClick();
  }

  static void success() {
    if (!_supported) return;
    HapticFeedback.mediumImpact();
  }

  static void warning() {
    if (!_supported) return;
    HapticFeedback.heavyImpact();
  }

  /// Appui sur réaction / like.
  static void react() => light();

  /// Envoi de message / publication.
  static void send() => medium();

  /// Navigation tab / sélection.
  static void navigate() => selection();
}
