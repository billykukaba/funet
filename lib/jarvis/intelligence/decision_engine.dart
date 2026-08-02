import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/intelligence/intention_analyzer.dart';
import 'package:funet/jarvis/intelligence/planning_engine.dart';
import 'package:funet/jarvis/intelligence/reasoning_engine.dart';
import 'package:funet/jarvis/models/jarvis_models.dart';

enum DecisionKind {
  /// Safe to proceed (e.g. open a tab) after user already asked.
  proceedSafe,

  /// Must ask the user before any side effect.
  requireConfirmation,

  /// Only explain / propose — no execution.
  proposeOnly,

  /// Hard deny (privacy / internal).
  deny,
}

class IntelligenceDecision {
  const IntelligenceDecision({
    required this.kind,
    required this.rationale,
    this.confirmationPrompt,
    this.autoExecute = false,
  });

  final DecisionKind kind;
  final String rationale;
  final String? confirmationPrompt;

  /// Never true for sensitive actions.
  final bool autoExecute;

  bool get requiresUserConfirmation =>
      kind == DecisionKind.requireConfirmation;
}

/// Chooses an adapted action — sensitive ops never auto-run.
class DecisionEngine {
  IntelligenceDecision decide({
    required UserIntention intention,
    required SituationAnalysis analysis,
    required IntelligencePlan plan,
  }) {
    if (analysis.coreIntent.kind == JarvisIntentKind.internalDenied) {
      return const IntelligenceDecision(
        kind: DecisionKind.deny,
        rationale: 'Accès interne refusé.',
        autoExecute: false,
      );
    }

    if (intention.domain == IntentionDomain.sensitivePublish) {
      return const IntelligenceDecision(
        kind: DecisionKind.requireConfirmation,
        rationale: 'Publication = action sensible (Human-in-the-Loop).',
        confirmationPrompt: 'Voulez-vous publier maintenant ?',
        autoExecute: false,
      );
    }

    if (intention.domain == IntentionDomain.fusion) {
      return const IntelligenceDecision(
        kind: DecisionKind.proposeOnly,
        rationale: 'Plan Fusion préparé — confirmation avant démarrage live.',
        confirmationPrompt:
            'Souhaitez-vous que je prépare votre Fusion selon ce plan ?',
        autoExecute: false,
      );
    }

    if (intention.domain == IntentionDomain.navigation ||
        intention.domain == IntentionDomain.correction) {
      return const IntelligenceDecision(
        kind: DecisionKind.proceedSafe,
        rationale: 'Navigation FUNET — action réversible.',
        autoExecute: true,
      );
    }

    if (intention.suggestedAgent != null) {
      return IntelligenceDecision(
        kind: DecisionKind.proposeOnly,
        rationale:
            'Déléguer à ${intention.suggestedAgent!.displayName} (préparation).',
        autoExecute: false,
      );
    }

    return const IntelligenceDecision(
      kind: DecisionKind.proposeOnly,
      rationale: 'Pas assez de signal pour exécuter — proposition seule.',
      autoExecute: false,
    );
  }
}
