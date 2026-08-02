/// Abonnement Premium — source de vérité locale (sandbox) non falsifiable
/// par un simple booléen UI. Le serveur réel restera autoritatif.
library;

import 'package:funet/core/integrity/security_log.dart';

enum PremiumStatus { free, active, expired, pendingPayment }

class PremiumSubscriptionSnapshot {
  const PremiumSubscriptionSnapshot({
    required this.userId,
    required this.status,
    this.startedAt,
    this.expiresAt,
    this.transactionId,
    this.autoRenew = false,
  });

  final String userId;
  final PremiumStatus status;
  final DateTime? startedAt;
  final DateTime? expiresAt;
  final String? transactionId;
  final bool autoRenew;

  bool get isActive {
    if (status != PremiumStatus.active) return false;
    if (expiresAt == null) return true;
    return expiresAt!.isAfter(DateTime.now());
  }

  /// Bonus de découverte modéré (0–1) — n’invente jamais de métriques.
  double get discoveryBoost => isActive ? 0.18 : 0.0;
}

/// Autorité Premium — le client ne peut pas forcer `active` sans transaction.
class PremiumSubscriptionAuthority {
  PremiumSubscriptionAuthority._();
  static final PremiumSubscriptionAuthority instance =
      PremiumSubscriptionAuthority._();

  final Map<String, PremiumSubscriptionSnapshot> _byUser = {};

  PremiumSubscriptionSnapshot get(String userId) {
    final snap = _byUser[userId] ??
        PremiumSubscriptionSnapshot(
          userId: userId,
          status: PremiumStatus.free,
        );
    if (snap.status == PremiumStatus.active &&
        snap.expiresAt != null &&
        snap.expiresAt!.isBefore(DateTime.now())) {
      final expired = PremiumSubscriptionSnapshot(
        userId: userId,
        status: PremiumStatus.expired,
        startedAt: snap.startedAt,
        expiresAt: snap.expiresAt,
        transactionId: snap.transactionId,
        autoRenew: false,
      );
      _byUser[userId] = expired;
      return expired;
    }
    return snap;
  }

  /// Refuse toute activation locale directe — seul un checkout sandbox/serveur.
  PremiumSubscriptionSnapshot rejectClientOverride(String userId) {
    FunetSecurityLog.instance.record(
      SecurityEvent(
        kind: SecurityEventKind.invalidPremium,
        message: 'Tentative d’override Premium côté client refusée',
        userId: userId,
      ),
    );
    return get(userId);
  }

  /// Enregistre un paiement sandbox (reste pending jusqu’au fournisseur réel).
  PremiumSubscriptionSnapshot markPendingFromCheckout({
    required String userId,
    required String transactionId,
    required bool autoRenew,
  }) {
    final snap = PremiumSubscriptionSnapshot(
      userId: userId,
      status: PremiumStatus.pendingPayment,
      transactionId: transactionId,
      autoRenew: autoRenew,
      startedAt: DateTime.now(),
    );
    _byUser[userId] = snap;
    return snap;
  }

  /// Réservé à une confirmation serveur réelle (non exposé à l’UI).
  /// En sandbox, volontairement non appelé depuis Flutter.
  PremiumSubscriptionSnapshot activateFromServer({
    required String userId,
    required String transactionId,
    required Duration duration,
    required bool autoRenew,
  }) {
    final now = DateTime.now();
    final snap = PremiumSubscriptionSnapshot(
      userId: userId,
      status: PremiumStatus.active,
      startedAt: now,
      expiresAt: now.add(duration),
      transactionId: transactionId,
      autoRenew: autoRenew,
    );
    _byUser[userId] = snap;
    return snap;
  }

  bool isPremium(String userId) => get(userId).isActive;
}

/// Score de classement équitable — Premium = bonus modéré, pas la 1ʳᵉ place.
abstract final class FunetFairRanking {
  static double score({
    required int uniqueViews,
    required int likes,
    required int comments,
    required int shares,
    required Duration avgWatch,
    required DateTime publishedAt,
    required bool premiumAuthor,
    required int reportCount,
    required bool suspectedSpam,
  }) {
    final engagement = likes * 3.0 + comments * 4.0 + shares * 5.0;
    final viewQuality = uniqueViews * (1 + avgWatch.inSeconds.clamp(0, 60) / 60);
    final ageHours =
        DateTime.now().difference(publishedAt).inHours.clamp(0, 720);
    final recency = 1.0 / (1 + ageHours / 48);
    final penalty = reportCount * 8.0 + (suspectedSpam ? 40.0 : 0);
    final premiumBoost = premiumAuthor ? 1.12 : 1.0; // +12 % max, transparent
    final raw = (engagement + viewQuality * 0.15) * recency * premiumBoost;
    return (raw - penalty).clamp(0, double.infinity);
  }
}
