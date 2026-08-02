import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:funet/core/models/user_profile.dart';

/// Session UI de l’utilisateur connecté — photo de profil réactive.
///
/// Source de vérité pour l’onglet « Moi », les avatars « me », et le profil.
/// Aucun appel API : mise à jour locale / démo uniquement.
class FunetCurrentUserStore extends ChangeNotifier {
  FunetCurrentUserStore._() : _user = _seedUser;

  static final FunetCurrentUserStore instance = FunetCurrentUserStore._();

  static final UserProfile _seedUser = UserProfile(
    id: 'u_1',
    displayName: 'NovaPulse',
    username: 'novapulse',
    bio: 'Creating global moments through FUNET Fusion.',
    profilePicture: 'https://picsum.photos/seed/funet-me/200',
    coverImage: 'https://picsum.photos/seed/funet-cover/1080/540',
    followersCount: 10500,
    likesCount: 432800,
    country: 'Sierra Leone',
    city: 'Freetown',
    online: true,
    messagingPrivacy: MessagingPrivacy.public,
    achievements: const ['Top 10 City', 'Trend Hunter', 'Fusion Host'],
    subscriptionType: SubscriptionType.premium,
    createdAt: DateTime.utc(2025, 8, 12),
  );

  UserProfile _user;
  Uint8List? _localAvatarBytes;
  int _avatarEpoch = 0;

  UserProfile get user => _user;

  /// Bytes locaux (picker) — priorité sur l’URL réseau.
  Uint8List? get localAvatarBytes => _localAvatarBytes;

  /// Incrémenté à chaque changement de photo (clé d’animation).
  int get avatarEpoch => _avatarEpoch;

  bool get hasProfilePicture =>
      _localAvatarBytes != null || _user.hasProfilePicture;

  String get profilePictureUrl => _user.profilePicture;

  bool isCurrentUserId(String? id) => id != null && id == _user.id;

  void updateUser(UserProfile next) {
    _user = next;
    notifyListeners();
  }

  /// Définit une photo réseau (URL). Efface les bytes locaux.
  void setProfilePictureUrl(String? url) {
    final trimmed = url?.trim() ?? '';
    _localAvatarBytes = null;
    _user = _user.copyWith(
      profilePicture: trimmed,
      clearProfilePicture: trimmed.isEmpty,
    );
    _avatarEpoch++;
    notifyListeners();
  }

  /// Photo choisie localement (galerie / fichier) — affichage immédiat.
  void setLocalAvatarBytes(Uint8List bytes) {
    if (bytes.isEmpty) return;
    _localAvatarBytes = bytes;
    // Marqueur non vide pour hasProfilePicture côté modèle.
    if (!_user.hasProfilePicture) {
      _user = _user.copyWith(profilePicture: 'local://avatar');
    }
    _avatarEpoch++;
    notifyListeners();
  }

  /// Supprime la photo → icône par défaut.
  void clearProfilePicture() {
    _localAvatarBytes = null;
    _user = _user.copyWith(clearProfilePicture: true);
    _avatarEpoch++;
    notifyListeners();
  }
}
