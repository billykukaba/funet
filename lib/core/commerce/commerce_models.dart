/// Commerce FUNET — Premium, paiements, promotions.
///
/// Aucun paiement n’est marqué succeeded sans fournisseur réel.
/// Les flux locaux restent en pending / cancelled / failed (sandbox).
library;

enum PaymentProvider {
  mobileMoney,
  mPesa,
  orangeMoney,
  airtelMoney,
  cardVisa,
  cardMastercard,
  sandbox,
}

enum PaymentStatus {
  initial,
  pending,
  authorized,
  succeeded,
  failed,
  cancelled,
  expired,
  refunded,
}

/// Seul [premiumSubscription] est achetable dans FUNET.
/// Les autres valeurs sont conservées pour compatibilité historique / rejet.
enum ProductType { premiumSubscription, contentPromotion, other }

class MoneyAmount {
  const MoneyAmount({required this.cents, required this.currency});

  /// Montant en centimes pour éviter les erreurs flottantes.
  final int cents;
  final String currency;

  double get major => cents / 100.0;

  String get display => '${major.toStringAsFixed(2)} $currency';

  static const premiumUsd = MoneyAmount(cents: 1000, currency: 'USD');
}

class PaymentTransaction {
  PaymentTransaction({
    required this.id,
    required this.userId,
    required this.provider,
    required this.productType,
    required this.amount,
    required this.status,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.providerReference,
    this.autoRenew = false,
    this.label = '',
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String userId;
  final PaymentProvider provider;
  final ProductType productType;
  final MoneyAmount amount;
  PaymentStatus status;
  final DateTime createdAt;
  DateTime updatedAt;
  String? providerReference;
  bool autoRenew;
  String label;
}

enum PromotionStatus {
  draft,
  pending,
  active,
  paused,
  completed,
  rejected,
  cancelled,
}

enum PromotionObjective { awareness, traffic, engagement, followers }

class PromotionCampaign {
  PromotionCampaign({
    required this.id,
    required this.userId,
    required this.contentId,
    required this.contentTitle,
    required this.budget,
    required this.objective,
    required this.audience,
    required this.region,
    required this.duration,
    this.status = PromotionStatus.draft,
    this.impressions = 0,
    this.views = 0,
    this.clicks = 0,
    this.follows = 0,
    this.spentCents = 0,
    DateTime? createdAt,
    this.startAt,
    this.endAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String userId;
  final String contentId;
  final String contentTitle;
  final MoneyAmount budget;
  final PromotionObjective objective;
  final String audience;
  final String region;
  final Duration duration;
  PromotionStatus status;
  int impressions;
  int views;
  int clicks;
  int follows;
  int spentCents;
  final DateTime createdAt;
  DateTime? startAt;
  DateTime? endAt;

  /// Estimation locale non contractuelle — pas de fausses vues garanties.
  int get estimatedImpressions {
    // Heuristique affichage uniquement (~$1 ≈ 80–120 impressions estimées).
    final base = (budget.cents / 100 * 100).round();
    return base.clamp(100, 100000);
  }
}

abstract class PaymentRepository {
  List<PaymentTransaction> history(String userId);
  Future<PaymentTransaction> startCheckout({
    required String userId,
    required PaymentProvider provider,
    required ProductType productType,
    required MoneyAmount amount,
    required bool autoRenew,
    String label = '',
  });
  Future<PaymentTransaction> cancel(String transactionId);
  Future<PaymentTransaction> markFailed(String transactionId, String reason);
  bool get isLiveProviderConnected;
}

/// Sandbox local — n’atteint JAMAIS [PaymentStatus.succeeded].
class LocalSandboxPaymentRepository implements PaymentRepository {
  LocalSandboxPaymentRepository._();
  static final LocalSandboxPaymentRepository instance =
      LocalSandboxPaymentRepository._();

  final List<PaymentTransaction> _tx = [];

  @override
  bool get isLiveProviderConnected => false;

  @override
  List<PaymentTransaction> history(String userId) =>
      _tx.where((t) => t.userId == userId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<PaymentTransaction> startCheckout({
    required String userId,
    required PaymentProvider provider,
    required ProductType productType,
    required MoneyAmount amount,
    required bool autoRenew,
    String label = '',
  }) async {
    // Économie FUNET : seul Premium 10 USD est achetable.
    if (productType != ProductType.premiumSubscription) {
      final rejected = PaymentTransaction(
        id: 'pay-rejected-${DateTime.now().microsecondsSinceEpoch}',
        userId: userId,
        provider: provider,
        productType: productType,
        amount: amount,
        status: PaymentStatus.failed,
        autoRenew: false,
        label: label.isEmpty ? 'Produit non vendu' : label,
        providerReference: 'rejected-only-premium',
      );
      _tx.insert(0, rejected);
      return rejected;
    }
    if (amount.cents != MoneyAmount.premiumUsd.cents ||
        amount.currency != MoneyAmount.premiumUsd.currency) {
      final rejected = PaymentTransaction(
        id: 'pay-rejected-${DateTime.now().microsecondsSinceEpoch}',
        userId: userId,
        provider: provider,
        productType: productType,
        amount: amount,
        status: PaymentStatus.failed,
        autoRenew: false,
        label: 'Montant Premium invalide',
        providerReference: 'rejected-price-mismatch',
      );
      _tx.insert(0, rejected);
      return rejected;
    }
    final tx = PaymentTransaction(
      id: 'pay-${DateTime.now().microsecondsSinceEpoch}',
      userId: userId,
      provider: provider,
      productType: ProductType.premiumSubscription,
      amount: MoneyAmount.premiumUsd,
      status: PaymentStatus.pending,
      autoRenew: autoRenew,
      label: label.isEmpty ? PremiumCatalog.title : label,
      providerReference: 'sandbox-pending',
    );
    _tx.insert(0, tx);
    return tx;
  }

  @override
  Future<PaymentTransaction> cancel(String transactionId) async {
    final tx = _tx.firstWhere((t) => t.id == transactionId);
    tx.status = PaymentStatus.cancelled;
    tx.updatedAt = DateTime.now();
    return tx;
  }

  @override
  Future<PaymentTransaction> markFailed(
    String transactionId,
    String reason,
  ) async {
    final tx = _tx.firstWhere((t) => t.id == transactionId);
    tx.status = PaymentStatus.failed;
    tx.updatedAt = DateTime.now();
    tx.providerReference = reason;
    return tx;
  }
}

abstract class PromotionRepository {
  List<PromotionCampaign> forUser(String userId);
  Future<PromotionCampaign> create(PromotionCampaign campaign);
  Future<PromotionCampaign> setStatus(
    String id,
    PromotionStatus status,
  );
}

class LocalPromotionRepository implements PromotionRepository {
  LocalPromotionRepository._();
  static final LocalPromotionRepository instance = LocalPromotionRepository._();

  final List<PromotionCampaign> _items = [];

  @override
  List<PromotionCampaign> forUser(String userId) =>
      _items.where((c) => c.userId == userId).toList();

  @override
  Future<PromotionCampaign> create(PromotionCampaign campaign) async {
    // Passage en pending — jamais d’impressions inventées.
    campaign.status = PromotionStatus.pending;
    _items.insert(0, campaign);
    return campaign;
  }

  @override
  Future<PromotionCampaign> setStatus(String id, PromotionStatus status) async {
    final c = _items.firstWhere((x) => x.id == id);
    c.status = status;
    if (status == PromotionStatus.active) {
      c.startAt ??= DateTime.now();
      // Pas de génération de fausses vues — compteurs restent à 0 jusqu’au backend.
    }
    if (status == PromotionStatus.cancelled ||
        status == PromotionStatus.paused ||
        status == PromotionStatus.completed) {
      c.endAt = DateTime.now();
    }
    return c;
  }
}

class PremiumCatalog {
  static const productId = 'funet_premium_monthly';
  static const title = 'FUNET Premium';
  static const price = MoneyAmount.premiumUsd;
  static const durationLabel = '1 mois';
  static const benefits = [
    'Meilleure opportunité de découverte (Explore) — sans fausses vues',
    'Badge Premium discret',
    'Personnalisation avancée du profil',
    'Qualité média et outils de création améliorés',
    'Statistiques et filtres avancés',
    'Outils Fusion / conférence étendus',
    'Historique Jarvis étendu',
  ];
}
