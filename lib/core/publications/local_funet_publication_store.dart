import 'package:flutter/foundation.dart';
import 'package:funet/core/channels/funet_channel_repository.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/publications/funet_publication_auth.dart';
import 'package:funet/core/publications/funet_publication_identity.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/features/publish/models/publish_type.dart';

/// Stockage **en mémoire (session UI)** des publications créées via le
/// compositeur — distinct de [MockData.publications] (fil Home mock).
///
/// **Honnêteté** : pas de sync multi-appareils, pas de backend.
/// Les publications de Chaîne ici **ne sont pas** injectées dans Home /
/// Flow / Découvrir (distribution inchangée — Prompt 3/4).
class LocalFunetPublicationStore extends ChangeNotifier {
  LocalFunetPublicationStore._();

  static final LocalFunetPublicationStore instance =
      LocalFunetPublicationStore._();

  final List<Publication> _items = [];
  int _seq = 0;

  List<Publication> get all => List.unmodifiable(_items);

  List<Publication> listByChannelId(String channelId) {
    final id = channelId.trim();
    return _items
        .where(
          (p) => p.isChannelAuthor && (p.channelId?.trim() == id),
        )
        .toList(growable: false);
  }

  List<Publication> listBySoundId(String soundId) {
    final id = soundId.trim();
    if (id.isEmpty) return const [];
    return _items
        .where((p) => p.soundId?.trim() == id)
        .toList(growable: false);
  }

  List<Publication> listPersonalByUserId(String userId) {
    final id = userId.trim();
    return _items
        .where(
          (p) => p.isPersonalAuthor && (p.authorUserId?.trim() == id),
        )
        .toList(growable: false);
  }

  @visibleForTesting
  void clearForTests() {
    _items.clear();
    _seq = 0;
    notifyListeners();
  }

  /// Crée et enregistre une publication sous l’identité demandée.
  ///
  /// [channelId] null / vide ⇒ compte personnel.
  /// Vérifie ownership Chaîne via [FunetPublicationAuth] (mémoire locale).
  Future<Publication> createFromComposer({
    required String text,
    PublishType? publishType,
    String? channelId,
    String? actorUserId,
    String? soundId,
    FunetChannelRepository? channelRepository,
  }) async {
    final actor =
        (actorUserId ?? FunetCurrentUserStore.instance.user.id).trim();
    final ch = channelId?.trim();
    final asChannel = ch != null && ch.isNotEmpty;

    final kind = asChannel
        ? PublicationAuthorKind.channel
        : PublicationAuthorKind.personal;

    FunetPublicationAuth.assertPublishIdentity(
      authorKind: kind,
      actorUserId: actor,
      channelId: asChannel ? ch : null,
      repository: channelRepository,
    );

    late final String displayName;
    late final String avatar;
    String? resolvedChannelId;
    String? resolvedUserId = actor;

    if (asChannel) {
      final channel = FunetPublicationAuth.requireCanPublishAsChannel(
        actorUserId: actor,
        channelId: ch,
        repository: channelRepository,
      );
      displayName = channel.name;
      avatar = FunetPublicationIdentity.channelAvatarUrl(channel);
      resolvedChannelId = channel.id;
      // Trace propriétaire (audit) — n’est pas l’auteur visible.
      resolvedUserId = actor;
    } else {
      final me = FunetCurrentUserStore.instance.user;
      displayName = me.displayName;
      avatar = me.profilePicture;
      resolvedChannelId = null;
    }

    _seq += 1;
    final now = DateTime.now().toUtc();
    final publication = Publication.withAuthor(
      id: 'pub_local_${now.millisecondsSinceEpoch}_$_seq',
      authorName: displayName,
      authorAvatar: avatar,
      type: _mapType(publishType),
      caption: text.trim(),
      mediaUrl: '',
      likes: 0,
      comments: 0,
      shares: 0,
      views: 0,
      authorKind: kind,
      authorUserId: resolvedUserId,
      channelId: resolvedChannelId,
      soundId: soundId,
      eventTime: now,
    );

    _items.insert(0, publication);
    notifyListeners();
    return publication;
  }

  static PublicationType _mapType(PublishType? type) {
    return switch (type) {
      PublishType.photo => PublicationType.photo,
      PublishType.video || PublishType.shortVideo => PublicationType.longVideo,
      PublishType.fuText => PublicationType.fuText,
      PublishType.discovert ||
      PublishType.eventAnnouncement ||
      PublishType.liveAnnouncement =>
        PublicationType.discovert,
      _ => PublicationType.fuText,
    };
  }
}
