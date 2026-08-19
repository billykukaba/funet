import 'package:funet/core/models/post_models.dart';

/// Types de recommandations intercalées dans le fil Home.
enum HomeFeedRecoKind {
  creators,
  lives,
  shortLives,
  fusions,
  events,
  premium,
  peopleYouMayKnow,
}

extension HomeFeedRecoKindLabel on HomeFeedRecoKind {
  String get title => switch (this) {
        HomeFeedRecoKind.creators => 'Créateurs à suivre',
        HomeFeedRecoKind.lives => 'Live maintenant',
        HomeFeedRecoKind.shortLives => 'Short Lives',
        HomeFeedRecoKind.fusions => 'Fusions populaires',
        HomeFeedRecoKind.events => 'Événements recommandés',
        HomeFeedRecoKind.premium => 'Comptes Premium',
        HomeFeedRecoKind.peopleYouMayKnow =>
          'Personnes que vous pourriez connaître',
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

  /// Nombre minimum de publications virtuelles pour que les inserts
  /// (25–35) soient observables avec les mocks courts.
  static const int demoMinPosts = 90;

  static List<HomeFeedEntry> compose(List<Publication> source) {
    if (source.isEmpty) return const [];

    final posts = _expand(source);
    final entries = <HomeFeedEntry>[];
    var sinceReco = 0;
    var recoSlot = 0;
    var nextGap = _intervalFor(0);
    HomeFeedRecoKind? lastKind;

    for (var i = 0; i < posts.length; i++) {
      final post = posts[i];
      entries.add(
        HomeFeedPostEntry(
          post: post,
          keyId: 'home-post-$i-${post.id}',
        ),
      );
      sinceReco++;

      if (sinceReco >= nextGap && i < posts.length - 1) {
        final kind = _nextKind(recoSlot, lastKind);
        entries.add(HomeFeedRecoEntry(kind: kind, slot: recoSlot));
        lastKind = kind;
        recoSlot++;
        sinceReco = 0;
        nextGap = _intervalFor(recoSlot);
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

  /// Intervalle déterministe entre 25 et 35 (jamais fixe → pas de rythme mécanique).
  static int _intervalFor(int slot) {
    return minInterval + ((slot * 7 + 3) % (maxInterval - minInterval + 1));
  }

  /// Alterne les kinds sans répéter immédiatement le même.
  static HomeFeedRecoKind _nextKind(int slot, HomeFeedRecoKind? last) {
    const order = HomeFeedRecoKind.values;
    var idx = slot % order.length;
    if (last != null && order[idx] == last) {
      idx = (idx + 1) % order.length;
    }
    return order[idx];
  }
}
