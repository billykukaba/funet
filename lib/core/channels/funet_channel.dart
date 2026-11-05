import 'package:funet/core/user/funet_username.dart';

/// Entité Chaîne FUNET — distincte du [UserProfile] personnel.
///
/// Persistance : via [LocalFunetChannelRepository] (mémoire / mock).
/// Remplaçable par un backend sans changer ce contrat de champs.
class FunetChannel {
  const FunetChannel({
    required this.id,
    required this.ownerUserId,
    required this.name,
    required this.handle,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    this.profileImageUrl,
    this.coverImageUrl,
    this.category,
    this.isActive = true,
  });

  final String id;

  /// Propriétaire = id [UserProfile] (ex. [FunetCurrentUserStore.user.id]).
  final String ownerUserId;

  /// Nom public affiché.
  final String name;

  /// Identifiant public sans @ (même règles que [FunetUsername]).
  final String handle;

  final String description;
  final String? profileImageUrl;
  final String? coverImageUrl;

  /// Catégorie professionnelle facultative (ex. « Design », « Commerce »).
  final String? category;

  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  String get handleDisplay => FunetUsername.formatHandle(handle);

  bool isOwnedBy(String userId) => ownerUserId == userId;

  FunetChannel copyWith({
    String? id,
    String? ownerUserId,
    String? name,
    String? handle,
    String? description,
    String? profileImageUrl,
    String? coverImageUrl,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    bool clearProfileImage = false,
    bool clearCoverImage = false,
    bool clearCategory = false,
  }) {
    return FunetChannel(
      id: id ?? this.id,
      ownerUserId: ownerUserId ?? this.ownerUserId,
      name: name ?? this.name,
      handle: handle ?? this.handle,
      description: description ?? this.description,
      profileImageUrl: clearProfileImage
          ? null
          : (profileImageUrl ?? this.profileImageUrl),
      coverImageUrl:
          clearCoverImage ? null : (coverImageUrl ?? this.coverImageUrl),
      category: clearCategory ? null : (category ?? this.category),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

/// Résultat de validation avant création / édition.
class FunetChannelValidation {
  const FunetChannelValidation._(this.errors);

  final Map<String, String> errors;

  bool get isValid => errors.isEmpty;

  static const nameKey = 'name';
  static const handleKey = 'handle';
  static const descriptionKey = 'description';
  static const ownerKey = 'ownerUserId';

  static FunetChannelValidation validate({
    required String name,
    required String handle,
    required String description,
    required String ownerUserId,
    bool Function(String handle)? isHandleTaken,
  }) {
    final errors = <String, String>{};
    final n = name.trim();
    if (n.isEmpty) {
      errors[nameKey] = 'Le nom est requis.';
    } else if (n.length < 2) {
      errors[nameKey] = 'Le nom doit contenir au moins 2 caractères.';
    } else if (n.length > 60) {
      errors[nameKey] = 'Le nom est trop long (60 caractères max).';
    }

    final h = FunetUsername.normalizeUsername(handle);
    if (h.isEmpty) {
      errors[handleKey] = 'L’identifiant est requis.';
    } else if (!FunetUsername.isUsernameValid(h)) {
      errors[handleKey] =
          'Identifiant invalide (3–24, lettres / chiffres / . _).';
    } else if (isHandleTaken != null && isHandleTaken(h)) {
      errors[handleKey] = 'Cet identifiant est déjà pris.';
    }

    if (description.trim().length > 500) {
      errors[descriptionKey] = 'Description trop longue (500 caractères max).';
    }

    if (ownerUserId.trim().isEmpty) {
      errors[ownerKey] = 'Propriétaire manquant.';
    }

    return FunetChannelValidation._(errors);
  }
}
