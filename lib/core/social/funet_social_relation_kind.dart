/// Contrat UI des relations sociales FUNET.
///
/// Distinct de :
/// - amitié / invitations messagerie ([MessageInvitationType]) ;
/// - abonnement Premium ([SubscriptionType]) ;
/// - suivi de sujet Tendance ([TendanceSessionStore]).
///
/// [channelSubscribe] s’utilise sur le profil Chaîne
/// ([ChannelProfilePage] + [FunetChannelSubscriptionStore]).
/// Les profils personnels restent sur [personalFollow].
enum FunetSocialRelationKind {
  /// Compte personnel → Suivre / Suivi.
  personalFollow,

  /// Chaîne FUNET → S’abonner / Abonné ([FunetChannel.id]).
  channelSubscribe,
}

/// Libellés et copy associés à [FunetSocialRelationKind].
abstract final class FunetFollowLabels {
  static String action(FunetSocialRelationKind kind, {required bool active}) {
    return switch (kind) {
      FunetSocialRelationKind.personalFollow => active ? 'Suivi' : 'Suivre',
      FunetSocialRelationKind.channelSubscribe =>
        active ? 'Abonné' : "S'abonner",
    };
  }

  static String semantics(
    FunetSocialRelationKind kind, {
    required bool active,
  }) {
    return switch (kind) {
      FunetSocialRelationKind.personalFollow => active
          ? 'Suivi — ne plus suivre cet utilisateur'
          : 'Suivre cet utilisateur',
      FunetSocialRelationKind.channelSubscribe => active
          ? 'Abonné à cette chaîne'
          : "S'abonner à cette chaîne",
    };
  }

  static String confirmUnfollowTitle(FunetSocialRelationKind kind) {
    return switch (kind) {
      FunetSocialRelationKind.personalFollow => 'Ne plus suivre ?',
      FunetSocialRelationKind.channelSubscribe => 'Se désabonner ?',
    };
  }

  static String confirmUnfollowBody(FunetSocialRelationKind kind) {
    return switch (kind) {
      FunetSocialRelationKind.personalFollow =>
        'Tu ne verras plus les publications de cet utilisateur en priorité dans ton fil.',
      FunetSocialRelationKind.channelSubscribe =>
        'Tu ne seras plus abonné à cette Chaîne. '
            'La distribution dans le fil n’est pas encore branchée.',
    };
  }

  static String confirmUnfollowAction(FunetSocialRelationKind kind) {
    return switch (kind) {
      FunetSocialRelationKind.personalFollow => 'Ne plus suivre',
      FunetSocialRelationKind.channelSubscribe => 'Se désabonner',
    };
  }
}
