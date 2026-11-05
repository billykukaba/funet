/// Rôles Fusion locaux (UI / session simulée — pas de sécurité réseau).
enum FusionRole {
  host,
  coHost,
  participant,
  audience,
}

extension FusionRoleLabel on FusionRole {
  String get labelFr {
    switch (this) {
      case FusionRole.host:
        return 'Host';
      case FusionRole.coHost:
        return 'Co-host';
      case FusionRole.participant:
        return 'Participant';
      case FusionRole.audience:
        return 'Audience';
    }
  }
}

/// Permissions locales de session (simulées).
abstract final class FusionPermissions {
  static bool canManageParticipants(FusionRole role) =>
      role == FusionRole.host || role == FusionRole.coHost;

  static bool canManageStage(FusionRole role) =>
      role == FusionRole.host || role == FusionRole.coHost;

  static bool canManageRooms(FusionRole role) =>
      role == FusionRole.host || role == FusionRole.coHost;

  static bool canRemoveFromFusion(FusionRole role) => role == FusionRole.host;

  static bool canMuteOthers(FusionRole role) =>
      role == FusionRole.host || role == FusionRole.coHost;

  static bool canJoinBreakout(FusionRole role) =>
      role != FusionRole.audience;
}
