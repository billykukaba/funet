import 'package:funet/jarvis/intelligence/intention_analyzer.dart';

/// Decomposes a goal into ordered steps (foundation planning).
class PlanningEngine {
  IntelligencePlan planFor(UserIntention intention) {
    switch (intention.domain) {
      case IntentionDomain.fusion:
        return IntelligencePlan(
          objective: intention.goal,
          steps: const [
            'Vérifier les paramètres (mode vocal / vidéo, horaire).',
            'Préparer l\'événement Fusion.',
            'Vérifier les participants autorisés.',
            'Demander confirmation avant de démarrer.',
          ],
        );
      case IntentionDomain.creator:
        return IntelligencePlan(
          objective: intention.goal,
          steps: const [
            'Clarifier le format (publication, Flow, Fusion).',
            'Préparer une idée / description.',
            'Proposer une prévisualisation.',
            'Demander confirmation avant publication.',
          ],
        );
      case IntentionDomain.sensitivePublish:
        return IntelligencePlan(
          objective: intention.goal,
          steps: const [
            'Vérifier le contenu prêt à publier.',
            'Demander confirmation explicite.',
            'Publier seulement après accord.',
          ],
        );
      case IntentionDomain.correction:
        return IntelligencePlan(
          objective: intention.goal,
          steps: const [
            'Annuler mentalement la cible précédente.',
            'Orienter vers la nouvelle intention.',
          ],
        );
      case IntentionDomain.navigation:
        return IntelligencePlan(
          objective: intention.goal,
          steps: const [
            'Identifier l\'écran FUNET demandé.',
            'Préparer la navigation.',
          ],
        );
      case IntentionDomain.social:
      case IntentionDomain.vision:
      case IntentionDomain.unknown:
        return IntelligencePlan(
          objective: intention.goal,
          steps: const [
            'Clarifier le besoin.',
            'Choisir l\'agent ou l\'action adaptée.',
          ],
        );
    }
  }
}

class IntelligencePlan {
  const IntelligencePlan({
    required this.objective,
    required this.steps,
  });

  final String objective;
  final List<String> steps;

  String get summary =>
      'Plan pour « $objective » : ${steps.asMap().entries.map((e) => '${e.key + 1}. ${e.value}').join(' ')}';
}
