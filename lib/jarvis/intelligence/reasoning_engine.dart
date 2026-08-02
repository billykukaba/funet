import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/engine/reasoning_engine.dart';
import 'package:funet/jarvis/intelligence/intention_analyzer.dart';
import 'package:funet/jarvis/models/jarvis_models.dart';

/// Situation analysis for the Intelligence Layer.
///
/// Does **not** replace Core [ReasoningEngine] (greeting / FAQ / nav kinds).
/// Architecture ready for future model integration — rule-based for now.
class CognitiveReasoningEngine {
  CognitiveReasoningEngine({ReasoningEngine? coreReasoning})
      : _core = coreReasoning ?? ReasoningEngine();

  final ReasoningEngine _core;

  /// Core lightweight intent (reused, not duplicated).
  JarvisIntent coreIntent(String text) => _core.analyze(text);

  SituationAnalysis analyze({
    required UserIntention intention,
    String? previousTarget,
  }) {
    final deductions = <String>[];

    if (intention.isCorrection) {
      deductions.add(
        'L\'utilisateur corrige une action précédente'
        '${previousTarget != null ? ' ($previousTarget)' : ''}.',
      );
      deductions.add(
        'Nouvelle cible : ${intention.suggestedCommand?.name ?? intention.goal}.',
      );
    }

    if (intention.domain == IntentionDomain.fusion) {
      deductions.add(
        'Objectif événementiel / Fusion — coordination Event + participants.',
      );
    }

    if (intention.domain == IntentionDomain.sensitivePublish) {
      deductions.add(
        'Action sensible détectée — confirmation humaine obligatoire.',
      );
    }

    if (intention.domain == IntentionDomain.creator) {
      deductions.add(
        'Visibilité / création de contenu — Creator Engine pertinent.',
      );
    }

    if (intention.suggestedAgent != null) {
      deductions.add(
        'Agent suggéré : ${intention.suggestedAgent!.displayName}.',
      );
    }

    if (deductions.isEmpty) {
      deductions.add('Analyse contextuelle limitée — intention générique.');
    }

    return SituationAnalysis(
      intention: intention,
      coreIntent: _core.analyze(intention.rawText),
      deductions: deductions,
      explanation: deductions.join(' '),
    );
  }
}

class SituationAnalysis {
  const SituationAnalysis({
    required this.intention,
    required this.coreIntent,
    required this.deductions,
    required this.explanation,
  });

  final UserIntention intention;
  final JarvisIntent coreIntent;
  final List<String> deductions;
  final String explanation;
}
