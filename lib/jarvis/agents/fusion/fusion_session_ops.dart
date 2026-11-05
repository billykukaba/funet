import 'package:funet/jarvis/agents/fusion/fusion_session_context.dart';

/// Résultat d'une opération Fusion abstraite (PAS de WebRTC / média réel).
class FusionActionResult {
  const FusionActionResult({
    required this.success,
    required this.message,
    this.code,
    this.details = const {},
    this.needsConfirmation = false,
    this.needsClarification = false,
    this.permissionDenied = false,
  });

  final bool success;
  final String message;
  final String? code;
  final Map<String, Object?> details;
  final bool needsConfirmation;
  final bool needsClarification;
  final bool permissionDenied;

  factory FusionActionResult.ok(
    String message, {
    String? code,
    Map<String, Object?> details = const {},
  }) {
    return FusionActionResult(
      success: true,
      message: message,
      code: code,
      details: details,
    );
  }

  factory FusionActionResult.fail(
    String message, {
    String? code,
    bool permissionDenied = false,
    bool needsClarification = false,
    bool needsConfirmation = false,
    Map<String, Object?> details = const {},
  }) {
    return FusionActionResult(
      success: false,
      message: message,
      code: code,
      permissionDenied: permissionDenied,
      needsClarification: needsClarification,
      needsConfirmation: needsConfirmation,
      details: details,
    );
  }
}

/// Contrats d'opérations session — implémentés côté FUNET, consommés par FusionEngine.
///
/// Aucun import Flutter. Aucun Action Engine parallèle.
abstract class FusionSessionOps {
  FusionSessionContext? currentContext();

  FusionActionResult createBreakoutRoom({required String name, int? capacity});

  FusionActionResult closeBreakoutRoom(String roomIdOrName);

  FusionActionResult moveParticipant(String participant, String roomIdOrName);

  FusionActionResult addToStage(String participant);

  FusionActionResult removeFromStage(String participant);

  FusionActionResult setPrimaryStage(String participant);

  FusionActionResult muteParticipant(String participant, {required bool muted});

  FusionActionResult removeFromFusion(String participant);

  FusionActionResult startWatchTogether({String? title});

  FusionActionResult startListenTogether({String? title});

  FusionActionResult startPoll({
    required String question,
    required List<String> options,
  });

  FusionActionResult stopActivity();

  FusionActionResult shareScreen();

  FusionActionResult stopSharing();

  FusionActionResult setCaptionsEnabled(bool enabled);

  FusionActionResult setTranslationEnabled(bool enabled);

  FusionActionResult setPreferredLanguage(String code);

  FusionActionResult joinRoom(String roomIdOrName);

  FusionActionResult leaveBreakoutToMain();
}

/// Host live pour brancher la session FUNET active (Call).
abstract final class FusionSessionOpsHost {
  static FusionSessionOps? live;
}

/// Étape d'un plan multi-actions.
class FusionPlanStep {
  const FusionPlanStep({
    required this.action,
    required this.label,
    this.participant,
    this.room,
    this.value,
    this.stepId,
    this.dependsOn,
    this.parallelGroup,
    this.agentCode,
  });

  final String action;
  final String label;
  final String? participant;
  final String? room;
  final String? value;
  final String? stepId;
  final List<String>? dependsOn;
  final String? parallelGroup;
  /// Specialized agent code (e.g. fusion_room) — mirrors JARVIS Core.
  final String? agentCode;
}

class FusionActionPlan {
  FusionActionPlan({
    required this.id,
    required this.steps,
    this.requireConfirmation = false,
    this.confirmationPrompt,
  });

  final String id;
  final List<FusionPlanStep> steps;
  final bool requireConfirmation;
  final String? confirmationPrompt;
  final List<FusionActionResult> results = [];

  bool get allSucceeded =>
      results.length == steps.length && results.every((r) => r.success);

  String summarize() {
    if (results.isEmpty) return 'Plan non exécuté.';
    final ok = results.where((r) => r.success).length;
    final fail = results.length - ok;
    final parts = results.map((r) => r.message).join(' ');
    if (fail == 0) return parts;
    return '$ok réussi(s), $fail échec(s). $parts';
  }
}
