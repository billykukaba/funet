/// Origine connue d’un son. Inconnue tant qu’aucune métadonnée ne la fixe.
enum FunetSoundOrigin { original, library, imported, unknown }

/// Droit de réutilisation. [unverified] n’autorise pas une nouvelle publication.
enum FunetSoundReuse { allowed, restricted, unverified }

enum FunetSoundAvailability { available, unavailable, deleted }

/// Son identifiable d’une vidéo FUNET.
///
/// Aucun titre ni artiste n’est inventé : [title] et [creatorLabel]
/// viennent des métadonnées ou du libellé « Son original » + l’auteur déjà connu.
class FunetSound {
  const FunetSound({
    required this.id,
    required this.title,
    this.creatorLabel,
    this.origin = FunetSoundOrigin.unknown,
    this.reuse = FunetSoundReuse.unverified,
    this.availability = FunetSoundAvailability.available,
    this.audioSource,
    this.duration,
    this.isDemonstration = false,
  });

  final String id;
  final String title;
  final String? creatorLabel;
  final FunetSoundOrigin origin;
  final FunetSoundReuse reuse;
  final FunetSoundAvailability availability;

  /// Fichier ou flux audio. Null : pas de préécoute possible.
  final String? audioSource;
  final Duration? duration;

  /// Vrai lorsque le son provient du catalogue de démonstration, pas d’un fichier réel.
  final bool isDemonstration;

  bool get canPreview =>
      availability == FunetSoundAvailability.available &&
      audioSource != null &&
      audioSource!.trim().isNotEmpty;

  bool get canReuse =>
      availability == FunetSoundAvailability.available &&
      reuse == FunetSoundReuse.allowed;

  String get originLabel => switch (origin) {
        FunetSoundOrigin.original => 'Son original',
        FunetSoundOrigin.library => 'Bibliothèque autorisée',
        FunetSoundOrigin.imported => 'Importé',
        FunetSoundOrigin.unknown => 'Origine non précisée',
      };
}

/// Vidéo reliée à un son, sans dupliquer le média.
class FunetSoundVideoRef {
  const FunetSoundVideoRef({
    required this.id,
    required this.author,
    required this.caption,
    required this.mediaUrl,
    this.demonstration = false,
  });

  final String id;
  final String author;
  final String caption;
  final String mediaUrl;
  final bool demonstration;
}
