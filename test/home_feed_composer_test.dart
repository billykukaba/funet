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

    // First reco appears after ~25–35 posts.
    final firstRecoIndex = feed.indexWhere((e) => e is HomeFeedRecoEntry);
    final postsBefore = feed
        .take(firstRecoIndex)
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

    final priority = recos
        .where(
          (r) => HomeFeedComposer.priorityKinds.contains(r.kind),
        )
        .length;
    expect(priority, greaterThan(1));
    expect(
      recos.where((r) => r.kind == HomeFeedRecoKind.shortLives),
      isNotEmpty,
    );
    expect(
      recos.where((r) => r.kind == HomeFeedRecoKind.shortVideos),
      isNotEmpty,
    );
    expect(
      recos.where((r) => r.kind == HomeFeedRecoKind.events),
      isNotEmpty,
    );
  });
}
