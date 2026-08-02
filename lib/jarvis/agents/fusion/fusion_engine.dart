import 'package:funet/jarvis/agents/agent_contract.dart';
import 'package:funet/jarvis/agents/fusion/event_manager.dart';
import 'package:funet/jarvis/agents/fusion/fusion_analyzer.dart';
import 'package:funet/jarvis/agents/fusion/participant_manager.dart';

/// Fusion-specific intent (sub-routing).
enum FusionIntent {
  createEvent,
  summarize,
  listParticipants,
  eventInfo,
  genericFusion,
}

/// Optional hooks to FUNET Fusion UI — no-op by default (reversible).
abstract class FusionFunetBridge {
  void openFusionSetup({String? joinCode});
  void openFusionCall({String? title});
  void openFusionSummary({String? title});
}

class NoopFusionFunetBridge implements FusionFunetBridge {
  @override
  void openFusionSetup({String? joinCode}) {}

  @override
  void openFusionCall({String? title}) {}

  @override
  void openFusionSummary({String? title}) {}
}

/// Fusion Engine — specialized intelligence for FUNET Fusion experiences.
///
/// Extends the previous stub; does not replace FusionSetupPage / FusionCallPage.
class FusionEngine extends JarvisSpecializedAgent {
  FusionEngine({
    EventManager? eventManager,
    ParticipantManager? participantManager,
    FusionAnalyzer? analyzer,
    FusionFunetBridge? funetBridge,
    bool participantsPermissionDefault = true,
  })  : _events = eventManager ?? EventManager(),
        _participants = participantManager ?? ParticipantManager(),
        _analyzer = analyzer ?? FusionAnalyzer(),
        _bridge = funetBridge ?? NoopFusionFunetBridge(),
        _participantsPermissionDefault = participantsPermissionDefault;

  final EventManager _events;
  final ParticipantManager _participants;
  final FusionAnalyzer _analyzer;
  final FusionFunetBridge _bridge;
  final bool _participantsPermissionDefault;

  EventManager get eventManager => _events;
  ParticipantManager get participantManager => _participants;
  FusionAnalyzer get analyzer => _analyzer;

  static const String handlerEngine = 'fusion_engine';
  static const String handlerEvent = 'event_manager';
  static const String handlerParticipants = 'participant_manager';
  static const String handlerAnalyzer = 'fusion_analyzer';

  @override
  JarvisAgentId get id => JarvisAgentId.fusion;

  @override
  Future<AgentResult> handle(AgentRequest request) async {
    if (_isDisallowedPrivate(request.text)) {
      return AgentResult.denied(
        'Fusion Engine n\'accède pas aux conversations privées hors session '
        'ni aux enregistrements non autorisés.',
      );
    }

    request.contextManager?.observe(request.text);

    final intent = resolveIntent(request.text);
    switch (intent) {
      case FusionIntent.createEvent:
        _bridge.openFusionSetup();
        final result = _events.prepareCreate();
        return AgentResult.selected(
          agentId: id,
          message: result.message,
          handler: handlerEvent,
        );
      case FusionIntent.summarize:
        _bridge.openFusionSummary();
        final result = _analyzer.summarize(
          title: request.contextManager?.conversation.extras['fusion_title'],
        );
        return AgentResult.selected(
          agentId: id,
          message: result.message,
          handler: handlerAnalyzer,
        );
      case FusionIntent.listParticipants:
        final permitted = _resolveParticipantPermission(request);
        final result = _participants.listParticipants(hasPermission: permitted);
        if (!result.allowed) {
          return AgentResult.denied(result.message);
        }
        return AgentResult.selected(
          agentId: id,
          message: result.message,
          handler: handlerParticipants,
        );
      case FusionIntent.eventInfo:
        final info = _events.describeCycle(
          const FusionEventInfo(
            title: 'Fusion en cours',
            phase: FusionEventPhase.live,
          ),
        );
        return AgentResult.selected(
          agentId: id,
          message: info.message,
          handler: handlerEvent,
        );
      case FusionIntent.genericFusion:
        return AgentResult.selected(
          agentId: id,
          message:
              'Fusion Engine prêt. '
              'Je peux préparer une Fusion, lister les participants autorisés '
              'ou résumer une session — sans remplacer l\'UI FUNET.',
          handler: handlerEngine,
        );
    }
  }

  FusionIntent resolveIntent(String utterance) {
    final n = _normalize(utterance);
    if (_isCreate(n)) return FusionIntent.createEvent;
    if (_isSummarize(n)) return FusionIntent.summarize;
    if (_isParticipants(n)) return FusionIntent.listParticipants;
    if (_isEventInfo(n)) return FusionIntent.eventInfo;
    return FusionIntent.genericFusion;
  }

  bool _resolveParticipantPermission(AgentRequest request) {
    final flag = request.contextManager?.conversation.extras['fusion_host'];
    if (flag == 'false' || flag == '0') return false;
    if (flag == 'true' || flag == '1') return true;
    // Explicit deny via request memory gate when probing private lists.
    if (_isDisallowedPrivate(request.text)) return false;
    return _participantsPermissionDefault;
  }

  String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\sàâäéèêëïîôùûüç]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  bool _isDisallowedPrivate(String text) {
    final n = text.toLowerCase();
    return n.contains('enregistrement secret') ||
        n.contains('messages privés') ||
        n.contains('message privé hors fusion') ||
        n.contains('espionner les participants');
  }

  bool _isCreate(String n) {
    return n.contains('crée une fusion') ||
        n.contains('cree une fusion') ||
        n.contains('créer une fusion') ||
        n.contains('creer une fusion') ||
        n.contains('lance une fusion') ||
        n.contains('démarre une fusion') ||
        n.contains('demarre une fusion') ||
        n.contains('ouvre une fusion');
  }

  bool _isSummarize(String n) {
    return n.contains('résume cette fusion') ||
        n.contains('resume cette fusion') ||
        n.contains('résumer cette fusion') ||
        n.contains('resumer cette fusion') ||
        n.contains('résume la fusion') ||
        n.contains('resume la fusion') ||
        (n.contains('fusion') &&
            (n.contains('résume') ||
                n.contains('resume') ||
                n.contains('résumer') ||
                n.contains('notes')));
  }

  bool _isParticipants(String n) {
    return n.contains('montre les participants') ||
        n.contains('montre moi les participants') ||
        n.contains('liste des participants') ||
        n.contains('qui est dans la fusion') ||
        n.contains('participants de la fusion') ||
        (n.contains('participants') &&
            (n.contains('montre') ||
                n.contains('liste') ||
                n.contains('qui')));
  }

  bool _isEventInfo(String n) {
    return n.contains('état de la fusion') ||
        n.contains('etat de la fusion') ||
        n.contains('info fusion') ||
        n.contains('cycle de la fusion');
  }
}
