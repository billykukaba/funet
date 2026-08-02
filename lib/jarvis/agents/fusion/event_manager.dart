/// Fusion event lifecycle helpers (foundation — no replacement of FUNET UI).
enum FusionEventPhase {
  drafting,
  scheduled,
  live,
  ended,
}

class FusionEventInfo {
  const FusionEventInfo({
    required this.title,
    required this.phase,
    this.mode = 'vocal',
    this.joinCode,
  });

  final String title;
  final FusionEventPhase phase;
  final String mode;
  final String? joinCode;
}

class EventManagerResult {
  const EventManagerResult({
    required this.message,
    required this.event,
  });

  final String message;
  final FusionEventInfo event;
}

class EventManager {
  EventManagerResult prepareCreate({String? title, String mode = 'vocal'}) {
    final event = FusionEventInfo(
      title: title?.trim().isNotEmpty == true ? title!.trim() : 'Nouvelle Fusion',
      phase: FusionEventPhase.drafting,
      mode: mode,
      joinCode: null,
    );
    return EventManagerResult(
      event: event,
      message:
          'Event Manager : préparation de « ${event.title} » '
          '(mode $mode). Ouvre Fusion Setup dans FUNET pour finaliser.',
    );
  }

  EventManagerResult describeCycle(FusionEventInfo event) {
    final phaseLabel = switch (event.phase) {
      FusionEventPhase.drafting => 'brouillon',
      FusionEventPhase.scheduled => 'planifiée',
      FusionEventPhase.live => 'en cours',
      FusionEventPhase.ended => 'terminée',
    };
    return EventManagerResult(
      event: event,
      message:
          'Fusion « ${event.title} » — phase $phaseLabel. '
          'Cycle : préparation → participants → live → résumé.',
    );
  }
}
