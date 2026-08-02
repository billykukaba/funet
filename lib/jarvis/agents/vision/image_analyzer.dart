import 'package:funet/jarvis/agents/vision/visual_context.dart';

/// Foundation image analysis — no cloud required.
///
/// Describes structure / readiness for FUNET; Azure details via VisionConnector.
class ImageAnalyzer {
  ImageAnalysisResult analyze({
    required VisualSituation situation,
    String? localDescription,
  }) {
    final notes = <String>[];

    if (!situation.hasImagePayload) {
      notes.add(
        'Aucune image jointe dans cette requête — analyse contextuelle seule.',
      );
    } else {
      notes.add('Image fournie pour analyse autorisée.');
    }

    notes.add('Objectif : ${situation.purpose} (surface ${situation.surface}).');

    if (situation.forPublication) {
      notes.add(
        'Pour une publication : privilégier un sujet clair, un bon contraste '
        'et une accroche textuelle courte.',
      );
    }

    final caption = localDescription?.trim().isNotEmpty == true
        ? localDescription!.trim()
        : situation.forPublication
            ? 'Visuel prêt à accompagner une publication FUNET.'
            : 'Éléments visuels détectés au niveau foundation (mock / local).';

    return ImageAnalysisResult(
      caption: caption,
      notes: notes,
      summary: '$caption ${notes.join(' ')}',
    );
  }
}

class ImageAnalysisResult {
  const ImageAnalysisResult({
    required this.caption,
    required this.notes,
    required this.summary,
  });

  final String caption;
  final List<String> notes;
  final String summary;
}
