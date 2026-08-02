/// Messages d’erreur utilisateur — courts, utiles, sans trace technique.
library;

abstract final class FunetUserErrors {
  static const networkUnavailable =
      'Réseau indisponible. Vérifie ta connexion.';
  static const serverUnavailable =
      'Service temporairement indisponible. Réessaie.';
  static const permissionDenied = 'Permission refusée.';
  static const contentDeleted = 'Ce contenu n’est plus disponible.';
  static const sessionExpired = 'Session expirée. Reconnecte-toi.';
  static const paymentNotValidated =
      'Paiement non validé. Aucun Premium activé.';
  static const actionTooFast = 'Action trop rapide. Attends un instant.';
  static const fileTooLarge = 'Fichier trop volumineux.';
  static const formatRejected = 'Format non accepté.';
  static const mediaTooLarge = 'Média trop volumineux pour l’envoi.';
  static const messageNotSent = 'Message non envoyé.';
  static const userNotFound = 'Utilisateur introuvable.';
  static const onlyPremiumProduct =
      'Seul l’abonnement Premium (10 USD) est achetable.';
}
