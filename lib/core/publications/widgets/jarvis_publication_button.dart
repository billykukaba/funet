import 'package:flutter/material.dart';
import 'package:funet/core/jarvis/jarvis_publication_assistant.dart';
import 'package:funet/core/jarvis/widgets/jarvis_glyph_icon.dart';
import 'package:funet/core/publications/funet_publication_kind.dart';

/// Petite présence JARVIS — bas droite, explique la publication au tap.
///
/// Utilise le **glyphe** JARVIS (symbole seul), jamais l’image marketing complète.
class JarvisPublicationButton extends StatelessWidget {
  const JarvisPublicationButton({
    super.key,
    required this.publication,
    this.size = 24,
  });

  final FunetPublicationContext publication;
  final double size;

  @override
  Widget build(BuildContext context) {
    return JarvisGlyphButton(
      size: size,
      opacity: 0.86,
      semanticLabel: 'Demander à Jarvis d’expliquer cette publication',
      tooltip: 'Jarvis — expliquer',
      onPressed: () => JarvisPublicationAssistant.explain(context, publication),
    );
  }
}
