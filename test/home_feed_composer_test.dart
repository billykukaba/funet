import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/features/home/presentation/widgets/home_feed_composer.dart';

void main() {
  test('HomeFeedComposer inserts rotating reco blocks every 25–35 posts', () {
    final feed = HomeFeedComposer.compose(MockData.publications);

    final posts = feed.whereType<HomeFeedPostEntry>().toList();
    final recos = feed.whereType<HomeFeedRecoEntry>().toList();

    expect(posts.length, greaterThanOrEqualTo(HomeFeedComposer.demoMinPosts));
    expect(recos, isNotEmpty);

    // Sections vidéo prioritaires en tête.
    expect(recos.first.kind, HomeFeedRecoKind.upcoming);
    expect(recos[1].kind, HomeFeedRecoKind.shortLives);

    // Premier insert cadencé après ~25–35 posts (hors pins de tête).
    final firstCadenced = feed.indexWhere(
      (e) => e is HomeFeedRecoEntry && (e as HomeFeedRecoEntry).slot >= 0,
    );
    final postsBefore = feed
        .take(firstCadenced)
        .whereType<HomeFeedPostEntry>()
        .length;
    expect(postsBefore, inInclusiveRange(25, 35));

    // No immediate kind repetition.
    for (var i = 1; i < recos.length; i++) {
      expect(recos[i].kind, isNot(recos[i - 1].kind));
    }

    // All kinds eventually appear when enough slots.
    if (recos.length >= HomeFeedRecoKind.values.length) {
      final kinds = recos.map((r) => r.kind).toSet();
      expect(kinds.length, HomeFeedRecoKind.values.length);
    }
  });
}
