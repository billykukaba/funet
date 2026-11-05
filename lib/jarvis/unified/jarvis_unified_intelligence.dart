import 'package:funet/jarvis/action/funet_actions.dart';
import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/intelligence/intelligence_layer.dart';
import 'package:funet/jarvis/intelligence/intention_analyzer.dart';
import 'package:funet/jarvis/intelligence/response_strategy.dart';
import 'package:funet/jarvis/unified/jarvis_capability.dart';

/// User-facing result of one unified JARVIS turn.
///
/// Internal capability ids are for tests / telemetry — never present them
/// as separate assistants in the [message].
class JarvisUnifiedReply {
  const JarvisUnifiedReply({
    required this.message,
    required this.capabilitiesUsed,
    required this.requiresConfirmation,
    required this.intelligence,
  });

  final String message;
  final List<JarvisCapability> capabilitiesUsed;
  final bool requiresConfirmation;
  final IntelligenceResult intelligence;

  bool get published => intelligence.published;
  FunetActionResult? get actionResult => intelligence.actionResult;
}

/// Single cognitive façade used by [JarvisCore] — one intelligence, many capabilities.
///
/// Prefer product entry [JarvisCore.interact]. This class remains for tests and
/// direct cognitive calls. Reuses [IntelligenceLayer] — not a second brain.
class JarvisUnifiedIntelligence {
  JarvisUnifiedIntelligence({IntelligenceLayer? intelligence})
      : _intelligence = intelligence ?? IntelligenceLayer();

  final IntelligenceLayer _intelligence;

  IntelligenceLayer get layer => _intelligence;

  /// Preferred API for Voice / Texte / UI.
  Future<JarvisUnifiedReply> respond(
    String utterance, {
    bool allowUserMemory = false,
    ResponseDetail detail = ResponseDetail.short,
  }) async {
    final result = await _intelligence.process(
      utterance,
      allowUserMemory: allowUserMemory,
      detail: detail,
    );

    final capabilities = _capabilitiesFor(result);
    return JarvisUnifiedReply(
      message: result.message,
      capabilitiesUsed: capabilities,
      requiresConfirmation: result.requiresConfirmation,
      intelligence: result,
    );
  }

  Future<JarvisUnifiedReply> confirmPublish({required bool userAccepted}) async {
    final result = await _intelligence.confirmPendingPublish(
      userAccepted: userAccepted,
    );
    return JarvisUnifiedReply(
      message: result.message,
      capabilitiesUsed: const [JarvisCapability.safety, JarvisCapability.creator],
      requiresConfirmation: false,
      intelligence: result,
    );
  }

  List<JarvisCapability> _capabilitiesFor(IntelligenceResult result) {
    final used = <JarvisCapability>{
      JarvisCapability.safety,
      JarvisCapability.memory,
    };

    final domain = result.intention.domain;
    if (domain == IntentionDomain.navigation ||
        domain == IntentionDomain.correction) {
      used.add(JarvisCapability.navigation);
    } else if (domain == IntentionDomain.creator ||
        domain == IntentionDomain.sensitivePublish) {
      used.add(JarvisCapability.creator);
    } else if (domain == IntentionDomain.fusion) {
      used.add(JarvisCapability.fusion);
    } else if (domain == IntentionDomain.social) {
      used.add(JarvisCapability.social);
    } else if (domain == IntentionDomain.vision) {
      used.add(JarvisCapability.vision);
    }

    final agent = result.agentResult?.agentId;
    if (agent != null) {
      used.add(_fromAgent(agent));
    }
    if (result.actionResult != null) {
      used.add(JarvisCapability.navigation);
    }
    return used.toList(growable: false);
  }

  JarvisCapability _fromAgent(JarvisAgentId id) {
    switch (id) {
      case JarvisAgentId.creator:
        return JarvisCapability.creator;
      case JarvisAgentId.fusion:
        return JarvisCapability.fusion;
      case JarvisAgentId.socialKnowledge:
        return JarvisCapability.social;
      case JarvisAgentId.vision:
        return JarvisCapability.vision;
      case JarvisAgentId.chat:
        return JarvisCapability.chat;
      case JarvisAgentId.discover:
        return JarvisCapability.discover;
    }
  }
}
