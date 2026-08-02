/// Préférence de notifications après abonnement (UI + point d’intégration futur).
enum FollowNotificationPreference {
  /// Toutes les notifications.
  all,

  /// Notifications personnalisées / pertinentes.
  personalized,

  /// Aucune notification.
  none,
}

extension FollowNotificationPreferenceX on FollowNotificationPreference {
  String get label => switch (this) {
        FollowNotificationPreference.all => 'Toutes les notifications',
        FollowNotificationPreference.personalized =>
          'Notifications personnalisées',
        FollowNotificationPreference.none => 'Aucune notification',
      };

  String get semanticsLabel => switch (this) {
        FollowNotificationPreference.all => 'Toutes les notifications activées',
        FollowNotificationPreference.personalized =>
          'Notifications personnalisées',
        FollowNotificationPreference.none => 'Notifications désactivées',
      };
}
