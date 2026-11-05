import 'package:flutter/foundation.dart';
import 'package:funet/core/channels/funet_channel.dart';
import 'package:funet/core/channels/funet_channel_exceptions.dart';
import 'package:funet/core/user/funet_username.dart';

/// Contrat dépôt Chaînes — implémentation locale mock aujourd’hui.
abstract class FunetChannelRepository {
  FunetChannel? getById(String id);
  FunetChannel? getByHandle(String handle);
  List<FunetChannel> listByOwner(String ownerUserId);
  List<FunetChannel> listActive();

  Future<FunetChannel> create({
    required String ownerUserId,
    required String name,
    required String handle,
    String description = '',
    String? category,
    String? profileImageUrl,
    String? coverImageUrl,
  });

  /// Mise à jour réservée au propriétaire ([actorUserId]).
  Future<FunetChannel> update(
    FunetChannel next, {
    required String actorUserId,
  });
}

/// Stockage **en mémoire** (session UI) — pas de sync serveur.
///
/// Remplaçable par une implémentation API sans changer [FunetChannel].
class LocalFunetChannelRepository extends ChangeNotifier
    implements FunetChannelRepository {
  LocalFunetChannelRepository._();

  static final LocalFunetChannelRepository instance =
      LocalFunetChannelRepository._();

  final Map<String, FunetChannel> _byId = {};
  int _seq = 0;

  @visibleForTesting
  void clearForTests() {
    _byId.clear();
    _seq = 0;
    notifyListeners();
  }

  bool isHandleTaken(String handle, {String? excludingChannelId}) {
    final h = FunetUsername.normalizeUsername(handle);
    for (final c in _byId.values) {
      if (excludingChannelId != null && c.id == excludingChannelId) continue;
      if (c.handle == h) return true;
    }
    return false;
  }

  @override
  FunetChannel? getById(String id) => _byId[id];

  @override
  FunetChannel? getByHandle(String handle) {
    final h = FunetUsername.normalizeUsername(handle);
    for (final c in _byId.values) {
      if (c.handle == h) return c;
    }
    return null;
  }

  @override
  List<FunetChannel> listByOwner(String ownerUserId) {
    return _byId.values
        .where((c) => c.ownerUserId == ownerUserId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  List<FunetChannel> listActive() {
    return _byId.values.where((c) => c.isActive).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<FunetChannel> create({
    required String ownerUserId,
    required String name,
    required String handle,
    String description = '',
    String? category,
    String? profileImageUrl,
    String? coverImageUrl,
  }) async {
    final validation = FunetChannelValidation.validate(
      name: name,
      handle: handle,
      description: description,
      ownerUserId: ownerUserId,
      isHandleTaken: isHandleTaken,
    );
    if (!validation.isValid) {
      throw FunetChannelValidationException(
        'Champs invalides.',
        fieldErrors: validation.errors,
      );
    }

    final now = DateTime.now().toUtc();
    _seq += 1;
    final channel = FunetChannel(
      id: 'ch_${now.millisecondsSinceEpoch}_$_seq',
      ownerUserId: ownerUserId.trim(),
      name: name.trim(),
      handle: FunetUsername.normalizeUsername(handle),
      description: description.trim(),
      profileImageUrl: profileImageUrl?.trim().isEmpty == true
          ? null
          : profileImageUrl?.trim(),
      coverImageUrl: coverImageUrl?.trim().isEmpty == true
          ? null
          : coverImageUrl?.trim(),
      category: category?.trim().isEmpty == true ? null : category?.trim(),
      createdAt: now,
      updatedAt: now,
      isActive: true,
    );
    _byId[channel.id] = channel;
    notifyListeners();
    return channel;
  }

  @override
  Future<FunetChannel> update(
    FunetChannel next, {
    required String actorUserId,
  }) async {
    final existing = _byId[next.id];
    if (existing == null) {
      throw const FunetChannelNotFoundException();
    }
    if (existing.ownerUserId != actorUserId) {
      throw const FunetChannelForbiddenException();
    }

    final validation = FunetChannelValidation.validate(
      name: next.name,
      handle: next.handle,
      description: next.description,
      ownerUserId: existing.ownerUserId,
      isHandleTaken: (h) => isHandleTaken(h, excludingChannelId: next.id),
    );
    if (!validation.isValid) {
      throw FunetChannelValidationException(
        'Champs invalides.',
        fieldErrors: validation.errors,
      );
    }

    final updated = existing.copyWith(
      name: next.name.trim(),
      handle: FunetUsername.normalizeUsername(next.handle),
      description: next.description.trim(),
      profileImageUrl: next.profileImageUrl,
      coverImageUrl: next.coverImageUrl,
      category: next.category,
      isActive: next.isActive,
      updatedAt: DateTime.now().toUtc(),
      clearProfileImage: next.profileImageUrl == null,
      clearCoverImage: next.coverImageUrl == null,
      clearCategory: next.category == null || next.category!.trim().isEmpty,
    );
    _byId[updated.id] = updated;
    notifyListeners();
    return updated;
  }
}
