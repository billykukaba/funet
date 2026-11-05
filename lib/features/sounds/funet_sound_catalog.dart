import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/core/publications/local_funet_publication_store.dart';
import 'package:funet/features/sounds/funet_sound.dart';

/// Catalogue local des sons.
///
/// Les clips Flow sans [FlowClip.soundId] exposent leur son original,
/// identifié par [FlowClip.clipId], pas par l’URL de lecture.
/// Aucun artiste ni titre de morceau n’est fabriqué.
/// Les clips marqués démonstration restent signalés comme tels.
abstract final class FunetSoundCatalog {
  static final Map<String, FunetSound> _registered = {};

  static void register(FunetSound sound) {
    _registered[sound.id] = sound;
  }

  static void clearRegisteredForTests() => _registered.clear();

  static FunetSound? byId(String id) => _registered[id];

  /// Son connu le plus récent : registre si l’id y est, sinon [sound].
  static FunetSound resolve(FunetSound sound) => _registered[sound.id] ?? sound;

  /// Son d’un clip, ou null pour un live ou un identifiant explicite inconnu.
  static FunetSound? forClip(FlowClip clip) {
    if (clip.isLive || clip.isShortLive) return null;
    final explicit = clip.soundId?.trim();
    if (explicit != null && explicit.isNotEmpty) {
      return _registered[explicit];
    }
    final key = _stableKey(clip);
    if (key == null) return null;
    return FunetSound(
      id: 'original:$key',
      title: 'Son original',
      creatorLabel: clip.author,
      origin: FunetSoundOrigin.original,
      reuse: FunetSoundReuse.unverified,
      isDemonstration: clip.demonstration,
    );
  }

  /// Vidéos accessibles qui référencent [soundId], sans doublon.
  ///
  /// Sources : clips de démonstration Flow, puis publications locales
  /// de la session. Pas de backend.
  static List<FunetSoundVideoRef> videosFor(String soundId) {
    final registered = _registered[soundId];
    if (registered != null &&
        registered.availability != FunetSoundAvailability.available) {
      return const [];
    }

    final seen = <String>{};
    final out = <FunetSoundVideoRef>[];
    for (final clip in FlowMockData.shortVideos) {
      if (clip.isLive || clip.isShortLive) continue;
      final sound = forClip(clip);
      if (sound == null || sound.id != soundId) continue;
      if (sound.availability != FunetSoundAvailability.available) continue;
      final refId = clip.clipId?.trim();
      final id = (refId != null && refId.isNotEmpty) ? refId : sound.id;
      if (!seen.add(id)) continue;
      out.add(
        FunetSoundVideoRef(
          id: id,
          author: clip.author,
          caption: clip.caption,
          mediaUrl: clip.mediaUrl,
          demonstration: clip.demonstration,
        ),
      );
    }
    for (final publication
        in LocalFunetPublicationStore.instance.listBySoundId(soundId)) {
      if (!seen.add(publication.id)) continue;
      out.add(
        FunetSoundVideoRef(
          id: publication.id,
          author: publication.authorName,
          caption: publication.caption,
          mediaUrl: publication.mediaUrl,
        ),
      );
    }
    return out;
  }

  static String? _stableKey(FlowClip clip) {
    final id = clip.clipId?.trim();
    if (id != null && id.isNotEmpty) return id;
    final author = clip.author.trim();
    final caption = clip.caption.trim();
    if (author.isEmpty && caption.isEmpty) return null;
    return '$author|${clip.type.name}|$caption';
  }
}
