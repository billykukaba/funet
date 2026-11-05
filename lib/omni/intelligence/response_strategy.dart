import 'package:funet/omni/identity/omni_identity.dart';
import 'package:funet/omni/intelligence/decision_engine.dart';
import 'package:funet/omni/intelligence/intention_analyzer.dart';
import 'package:funet/omni/intelligence/planning_engine.dart';
import 'package:funet/omni/intelligence/reasoning_engine.dart';

enum ResponseDetail { short, detailed }

/// Formats natural, context-adapted replies.
class ResponseStrategy {
  String compose({
    required UserIntention intention,
    required SituationAnalysis analysis,
    required IntelligencePlan plan,
    required IntelligenceDecision decision,
    ResponseDetail detail = ResponseDetail.short,
    String? agentMessage,
  }) {
    if (decision.kind == DecisionKind.deny) {
      return decision.rationale;
    }

    if (intention.domain == IntentionDomain.sensitivePublish) {
      return decision.confirmationPrompt ??
          'Voulez-vous publier maintenant ?';
    }

    if (intention.isCorrection) {
      final target = intention.suggestedCommand?.name ?? 'la nouvelle cible';
      return 'D\'accord, j\'adapte : ${intention.goal} '
          '(au lieu de ${intention.correctedFrom ?? 'l\'action précédente'}). '
          'Je prépare $target.';
    }

    if (intention.domain == IntentionDomain.fusion) {
      final body = detail == ResponseDetail.detailed
          ? plan.summary
          : 'Je comprends : ${intention.goal}. '
              'Plan en ${plan.steps.length} étapes prêt.';
      final ask = decision.confirmationPrompt;
      return ask == null ? body : '$body $ask';
    }

    if (intention.domain == IntentionDomain.creator ||
        intention.domain == IntentionDomain.social ||
        intention.domain == IntentionDomain.vision) {
      if (agentMessage != null && agentMessage.isNotEmpty) {
        return toOmniVoice(agentMessage);
      }
      return 'Je m\'en occupe : ${intention.goal}.';
    }

    if (intention.domain == IntentionDomain.navigation) {
      return 'Je prépare ${intention.goal}.';
    }

    if (agentMessage != null && agentMessage.isNotEmpty) {
      return toOmniVoice(agentMessage);
    }

    if (detail == ResponseDetail.detailed) {
      return toOmniVoice('${analysis.explanation} ${plan.summary}');
    }

    return 'Je comprends : ${intention.goal}.';
  }

  /// Strips internal module branding so only OMNI speaks to the user.
  String toOmniVoice(String raw) {
    var text = raw.trim();
    const replacements = <String, String>{
      'Creator Engine prêt. ': '',
      'Creator Engine → ': '',
      'Creator Engine — ': '',
      'Creator Engine : ': '',
      'Creator Engine': 'OMNI',
      'Fusion Engine prêt. ': '',
      'Fusion Engine n\'': 'Je n\'',
      'Fusion Engine — ': '',
      'Fusion Engine : ': '',
      'Fusion Engine': 'OMNI',
      'Social Knowledge Engine prêt. ': '',
      'Social Knowledge Engine n\'': 'Je n\'',
      'Social Knowledge Engine — ': '',
      'Social Knowledge Engine : ': '',
      'Social Knowledge Engine': 'OMNI',
      'Vision Engine → Creator Engine : ': '',
      'Vision Engine — Image Analyzer : ': '',
      'Vision Engine — ': '',
      'Vision Engine : ': '',
      'Vision Engine': 'OMNI',
      'Content Analyzer : ': '',
      'Content Analyzer': 'analyse',
      'Image Analyzer : ': '',
    };
    for (final entry in replacements.entries) {
      text = text.replaceAll(entry.key, entry.value);
    }
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (text.isEmpty) {
      return 'Je m\'en occupe.';
    }
    // Prefer first-person continuity when a capability leftover remains.
    if (text.startsWith('OMNI ')) {
      text = text.substring('OMNI '.length);
    }
    return OmniIdentity.instance.speak(text);
  }
}
