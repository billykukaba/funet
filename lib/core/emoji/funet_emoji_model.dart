import 'package:flutter/foundation.dart';

/// Modèle emoji premium FUNET — Unicode vivant + Rive optionnel.
@immutable
class FunetEmojiModel {
  const FunetEmojiModel({
    required this.id,
    required this.name,
    required this.glyph,
    this.rivePath,
    this.stateMachine,
    this.category = FunetEmojiCategory.smileys,
  });

  final String id;
  final String name;

  /// Glyph Unicode (toujours dispo — fallback si Rive absent).
  final String glyph;

  /// Asset `.riv` optionnel (`assets/rive/...`).
  final String? rivePath;
  final String? stateMachine;
  final FunetEmojiCategory category;

  bool get hasRive =>
      rivePath != null && rivePath!.trim().isNotEmpty;
}

enum FunetEmojiCategory {
  smileys,
  gestures,
  hearts,
  celebration,
  animals,
  food,
  travel,
  objects,
  symbols,
}
