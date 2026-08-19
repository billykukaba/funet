import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/interactions/discovert_favorites_store.dart';
import 'package:funet/core/interactions/home_publication_pulse_bus.dart';
import 'package:funet/core/models/post_models.dart';

void main() {
  group('Module 6 — Favorite store sync', () {
    setUp(DiscovertFavoritesStore.items.clear);

    test('toggle notifies listeners', () {
      var ticks = 0;
      void listener() => ticks++;
      DiscovertFavoritesStore.instance.addListener(listener);
      addTearDown(
        () => DiscovertFavoritesStore.instance.removeListener(listener),
      );

      const post = Publication(
        id: 'dv-1',
        type: PublicationType.discovert,
        authorName: 'A',
        authorAvatar: 'https://example.com/a.jpg',
        caption: 'c',
        mediaUrl: 'https://example.com/m.jpg',
        likes: 1,
        comments: 0,
        shares: 0,
        views: 10,
        discovertTitle: 'T',
      );

      expect(DiscovertFavoritesStore.isSaved('dv-1'), isFalse);
      DiscovertFavoritesStore.toggle(post);
      expect(DiscovertFavoritesStore.isSaved('dv-1'), isTrue);
      expect(ticks, 1);
      DiscovertFavoritesStore.toggle(post);
      expect(DiscovertFavoritesStore.isSaved('dv-1'), isFalse);
      expect(ticks, 2);
    });
  });

  group('Module 6 — pulse bus', () {
    test('registerLike + pulseLike invokes callback', () {
      var called = 0;
      void cb() => called++;
      HomePublicationPulseBus.registerLike('p1', cb);
      addTearDown(() => HomePublicationPulseBus.unregisterLike('p1', cb));
      HomePublicationPulseBus.pulseLike('p1');
      expect(called, 1);
      HomePublicationPulseBus.pulseLike('missing');
      expect(called, 1);
    });
  });
}
