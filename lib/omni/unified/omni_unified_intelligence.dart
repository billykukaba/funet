import 'package:funet/omni/action/funet_actions.dart';
import 'package:funet/omni/agents/agent_contract.dart';
import 'package:funet/omni/intelligence/intelligence_layer.dart';
import 'package:funet/omni/intelligence/intention_analyzer.dart';
import 'package:funet/omni/intelligence/response_strategy.dart';
import 'package:funet/omni/unified/omni_capability.dart';

/// User-facing result of one unified OMNI turn.
///
/// Internal capability ids are for tests / telemetry — never present them
/// as separate assistants in the [message].
class OmniUnifiedReply {
  const OmniUnifiedReply({
    required this.message,
    required this.capabilitiesUsed,
    required this.requiresConfirmation,
    required this.intelligence,
  });

  final String message;
  final List<OmniCapability> capabilitiesUsed;
  final bool requiresConfirmation;
  final IntelligenceResult intelligence;

  bool get published => intelligence.published;
  FunetActionResult? get actionResult => intelligence.actionResult;
}

/// Single cognitive façade used by [OmniCore] — one intelligence, many capabilities.
///
/// Prefer product entry [OmniCore.interact]. This class remains for tests and
/// direct cognitive calls. Reuses [IntelligenceLayer] — not a second brain.
class OmniUnifiedIntelligence {
  OmniUnifiedIntelligence({IntelligenceLayer? intelligence})
      : _intelligence = intelligence ?? IntelligenceLayer();

  final IntelligenceLayer _intelligence;

  IntelligenceLayer get layer => _intelligence;

  /// Preferred API for Voice / Texte / UI.
  Future<OmniUnifiedReply> respond(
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
    return OmniUnifiedReply(
      message: result.message,
      capabilitiesUsed: capabilities,
      requiresConfirmation: result.requiresConfirmation,
      intelligence: result,
    );
  }

  Future<OmniUnifiedReply> confirmPublish({required bool userAccepted}) async {
    final result = await _intelligence.confirmPendingPublish(
      userAccepted: userAccepted,
    );
    return OmniUnifiedReply(
      message: result.message,
      capabilitiesUsed: const [OmniCapability.safety, OmniCapability.creator],
      requiresConfirmation: false,
      intelligence: result,
    );
  }

  List<OmniCapability> _capabilitiesFor(IntelligenceResult result) {
    final used = <OmniCapability>{
      OmniCapability.safety,
      OmniCapability.memory,
    };

    final domain = result.intention.domain;
    if (domain == IntentionDomain.navigation ||
        domain == IntentionDomain.correction) {
      used.add(OmniCapability.navigation);
    } else if (domain == IntentionDomain.creator ||
        domain == IntentionDomain.sensitivePublish) {
      used.add(OmniCapability.creator);
    } else if (domain == IntentionDomain.fusion) {
      used.add(OmniCapability.fusion);
    } else if (domain == IntentionDomain.social) {
      used.add(OmniCapability.social);
    } else if (domain == IntentionDomain.vision) {
      used.add(OmniCapability.vision);
    }

    final agent = result.agentResult?.agentId;
    if (agent != null) {
      used.add(_fromAgent(agent));
    }
    if (result.actionResult != null) {
      used.add(OmniCapability.navigation);
    }
    return used.toList(growable: false);
  }

  OmniCapability _fromAgent(OmniAgentId id) {
    switch (id) {
      case OmniAgentId.creator:
        return OmniCapability.creator;
      case OmniAgentId.fusion:
        return OmniCapability.fusion;
      case OmniAgentId.socialKnowledge:
        return OmniCapability.social;
      case OmniAgentId.vision:
        return OmniCapability.vision;
      case OmniAgentId.chat:
        return OmniCapability.chat;
      case OmniAgentId.discover:
        return OmniCapability.discover;
    }
  }
}
