/// Participant presence — authorized roster only (Tome 0).
class FusionParticipant {
  const FusionParticipant({
    required this.displayName,
    this.isHost = false,
    this.isPresent = true,
  });

  final String displayName;
  final bool isHost;
  final bool isPresent;
}

enum ParticipantAccessLevel {
  /// Host / organizer may see authorized roster.
  authorized,

  /// Guest may see presence counts only.
  limited,

  /// Denied — private probe or no permission.
  denied,
}

class ParticipantManagerResult {
  const ParticipantManagerResult({
    required this.allowed,
    required this.message,
    this.participants = const [],
    this.access = ParticipantAccessLevel.denied,
  });

  final bool allowed;
  final String message;
  final List<FusionParticipant> participants;
  final ParticipantAccessLevel access;
}

class ParticipantManager {
  /// Default public demo roster (same spirit as Fusion setup mocks — not PII vault).
  static const List<FusionParticipant> demoRoster = [
    FusionParticipant(displayName: 'Vous', isHost: true),
    FusionParticipant(displayName: 'SkyRift'),
    FusionParticipant(displayName: 'OceanRae'),
  ];

  ParticipantManagerResult listParticipants({
    required bool hasPermission,
    List<FusionParticipant>? roster,
  }) {
    if (!hasPermission) {
      return const ParticipantManagerResult(
        allowed: false,
        access: ParticipantAccessLevel.denied,
        message:
            'Participant Manager : permission refusée. '
            'La liste détaillée des participants nécessite une autorisation '
            '(hôte ou consentement de session).',
      );
    }

    final list = roster ?? demoRoster;
    final present = list.where((p) => p.isPresent).length;
    final names = list.map((p) => p.displayName).join(', ');

    return ParticipantManagerResult(
      allowed: true,
      access: ParticipantAccessLevel.authorized,
      participants: list,
      message:
          'Participant Manager : $present présent(s) — $names. '
          'Accès limité aux informations autorisées de la session.',
    );
  }

  ParticipantManagerResult presenceSummary({
    required bool hasPermission,
    int? count,
  }) {
    if (!hasPermission) {
      return const ParticipantManagerResult(
        allowed: false,
        access: ParticipantAccessLevel.denied,
        message:
            'Participant Manager : accès présence refusé sans permission.',
      );
    }
    final n = count ?? demoRoster.where((p) => p.isPresent).length;
    return ParticipantManagerResult(
      allowed: true,
      access: ParticipantAccessLevel.limited,
      message: 'Présence autorisée : $n participant(s) connecté(s).',
    );
  }
}
