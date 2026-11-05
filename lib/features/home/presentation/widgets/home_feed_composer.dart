import 'package:funet/core/models/post_models.dart';

/// Types de recommandations intercalées dans le fil Home.
enum HomeFeedRecoKind {
  creators,
  lives,
  fusions,
  events,
  premium,
  peopleYouMayKnow,
  shortLives,
  shortVideos,
}

extension HomeFeedRecoKindLabel on HomeFeedRecoKind {
  String get title => switch (this) {
        HomeFeedRecoKind.creators => 'Créateurs à suivre',
        HomeFeedRecoKind.lives => 'Vidéos populaires',
        HomeFeedRecoKind.fusions => 'Fusions populaires',
        HomeFeedRecoKind.events => 'Annonces',
        HomeFeedRecoKind.premium => 'Comptes Premium',
        HomeFeedRecoKind.peopleYouMayKnow =>
          'Personnes que vous pourriez connaître',
        HomeFeedRecoKind.shortLives => 'Short Lives',
        HomeFeedRecoKind.shortVideos => 'Vidéos courtes',
      };
}

/// Entrée du fil Home (publication ou bloc de recommandation).
sealed class HomeFeedEntry {
  const HomeFeedEntry();
}

class HomeFeedPostEntry extends HomeFeedEntry {
  const HomeFeedPostEntry({
    required this.post,
    required this.keyId,
  });

  final Publication post;
  final String keyId;
}

class HomeFeedRecoEntry extends HomeFeedEntry {
  const HomeFeedRecoEntry({
    required this.kind,
    required this.slot,
  });

  final HomeFeedRecoKind kind;
  final int slot;
}

/// Compose le fil : publications + blocs reco tous les ~25–35 posts.
///
/// Si le catalogue mock est court, les publications sont recyclées pour
/// permettre un défilement naturel (clés uniques via [keyId]).
abstract final class HomeFeedComposer {
  static const int minInterval = 25;
  static const int maxInterval = 35;

  /// Écart entre Short Lives, vidéos courtes et annonces
  /// une fois le premier bloc général posé.
  static const int priorityInterval = 10;

  /// Écart des autres blocs après le premier, pour que chaque catégorie
  /// apparaisse dans le fil de démonstration sans resserrer l’ouverture.
  static const int laterGeneralMin = 14;

  static const List<HomeFeedRecoKind> priorityKinds = [
    HomeFeedRecoKind.shortLives,
    HomeFeedRecoKind.shortVideos,
    HomeFeedRecoKind.events,
  ];

  static const List<HomeFeedRecoKind> generalKinds = [
    HomeFeedRecoKind.creators,
    HomeFeedRecoKind.lives,
    HomeFeedRecoKind.fusions,
    HomeFeedRecoKind.premium,
    HomeFeedRecoKind.peopleYouMayKnow,
  ];

  /// Nombre minimum de publications virtuelles pour que les inserts
  /// (25–35) soient observables avec les mocks courts.
  static const int demoMinPosts = 90;

  static List<HomeFeedEntry> compose(List<Publication> source) {
    if (source.isEmpty) return const [];

    // Annonces (Discovert) → carrousel horizontal dédié, pas le fil vertical.
    final posts = _expand(
      source.where((p) => !p.isDiscovert).toList(growable: false),
    );
    final entries = <HomeFeedEntry>[];
    var sinceGeneral = 0;
    var sincePriority = 0;
    var recoSlot = 0;
    var generalIndex = 0;
    var prioritySlot = 0;
    var nextGap = _intervalFor(0);
    var priorityArmed = false;
    HomeFeedRecoKind? lastKind;

    for (var i = 0; i < posts.length; i++) {
      final post = posts[i];
      entries.add(
        HomeFeedPostEntry(
          post: post,
          keyId: 'home-post-$i-${post.id}',
        ),
      );
      sinceGeneral++;
      if (priorityArmed) sincePriority++;
      if (i >= posts.length - 1) continue;

      if (!priorityArmed && sinceGeneral >= nextGap) {
        final kind = _nextGeneralKind(generalIndex, lastKind);
        entries.add(HomeFeedRecoEntry(kind: kind, slot: recoSlot));
        lastKind = kind;
        generalIndex++;
        recoSlot++;
        sinceGeneral = 0;
        nextGap = _generalInterval(generalIndex);
        priorityArmed = true;
        sincePriority = 0;
        continue;
      }

      if (priorityArmed && sincePriority >= priorityInterval) {
        final kind = _nextPriorityKind(prioritySlot, lastKind);
        entries.add(HomeFeedRecoEntry(kind: kind, slot: recoSlot));
        lastKind = kind;
        prioritySlot++;
        recoSlot++;
        sincePriority = 0;
        continue;
      }

      if (priorityArmed && sinceGeneral >= nextGap) {
        final kind = _nextGeneralKind(generalIndex, lastKind);
        entries.add(HomeFeedRecoEntry(kind: kind, slot: recoSlot));
        lastKind = kind;
        generalIndex++;
        recoSlot++;
        sinceGeneral = 0;
        nextGap = _generalInterval(generalIndex);
      }
    }

    return entries;
  }

  static List<Publication> _expand(List<Publication> source) {
    if (source.length >= demoMinPosts) return source;
    final out = <Publication>[];
    var i = 0;
    while (out.length < demoMinPosts) {
      out.add(source[i % source.length]);
      i++;
    }
    return out;
  }

  /// Premier intervalle : 25 à 35. Les suivants restent dans une
  /// bande plus courte pour répartir les catégories sans rythme fixe.
  static int _intervalFor(int slot) {
    return minInterval + ((slot * 7 + 3) % (maxInterval - minInterval + 1));
  }

  static int _generalInterval(int slot) {
    if (slot == 0) return _intervalFor(0);
    return laterGeneralMin + ((slot * 5 + 1) % 5);
  }

  static HomeFeedRecoKind _nextFrom(
    List<HomeFeedRecoKind> order,
    int slot,
    HomeFeedRecoKind? last,
  ) {
    var idx = slot % order.length;
    if (last != null && order[idx] == last) {
      idx = (idx + 1) % order.length;
    }
    return order[idx];
  }

  static HomeFeedRecoKind _nextGeneralKind(int slot, HomeFeedRecoKind? last) =>
      _nextFrom(generalKinds, slot, last);

  static HomeFeedRecoKind _nextPriorityKind(int slot, HomeFeedRecoKind? last) =>
      _nextFrom(priorityKinds, slot, last);
}
