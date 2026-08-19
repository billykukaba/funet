import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/features/home/presentation/widgets/home_feed_arrival_controller.dart';
import 'package:funet/features/home/presentation/widgets/home_incoming_mock_data.dart';

void main() {
  Publication pub(String id) => Publication(
        id: id,
        authorName: 'A',
        authorAvatar: '',
        type: PublicationType.fuText,
        caption: 'c',
        mediaUrl: '',
        likes: 0,
        comments: 0,
        shares: 0,
        views: 0,
      );

  group('HomeFeedArrivalController (Module 5)', () {
    test('bootstrap fige le catalogue', () {
      final c = HomeFeedArrivalController();
      c.bootstrap([pub('a'), pub('b')]);
      expect(c.committed.map((p) => p.id), ['a', 'b']);
      expect(c.pendingCount, 0);
    });

    test('hors sommet : offerIncoming → pending, committed inchangé', () {
      final c = HomeFeedArrivalController();
      c.bootstrap([pub('a')]);
      c.reportScrollPixels(200);
      c.offerIncoming([pub('n1'), pub('n2')]);
      expect(c.pendingCount, 2);
      expect(c.committed.map((p) => p.id), ['a']);
    });

    test('au sommet : offerIncoming fusionne sans pending', () {
      final c = HomeFeedArrivalController();
      c.bootstrap([pub('a')]);
      c.reportScrollPixels(0);
      c.offerIncoming([pub('n1')]);
      expect(c.pendingCount, 0);
      expect(c.committed.first.id, 'n1');
      expect(c.wasJustRevealed('n1'), isTrue);
    });

    test('revealPending insère en tête et vide le compteur', () {
      final c = HomeFeedArrivalController();
      c.bootstrap([pub('a')]);
      c.reportScrollPixels(300);
      c.offerIncoming([pub('n1'), pub('n2')]);
      final ids = c.revealPending();
      expect(ids, ['n1', 'n2']);
      expect(c.pendingCount, 0);
      expect(c.committed.take(2).map((p) => p.id), ['n1', 'n2']);
    });

    test('dédoublonnage : même id ignoré', () {
      final c = HomeFeedArrivalController();
      c.bootstrap([pub('a')]);
      c.reportScrollPixels(100);
      c.offerIncoming([pub('a'), pub('n1')]);
      expect(c.pendingCount, 1);
      expect(c.pending.single.id, 'n1');
      c.offerIncoming([pub('n1')]);
      expect(c.pendingCount, 1);
    });

    test('syncCatalog live : pending si scrollé', () {
      final c = HomeFeedArrivalController();
      c.bootstrap([pub('a')]);
      c.reportScrollPixels(160);
      c.syncCatalog([pub('live-1'), pub('a')]);
      expect(c.pendingCount, 1);
      expect(c.committed.map((p) => p.id), ['a']);
    });

    test('dismissPending marque vu sans insertion', () {
      final c = HomeFeedArrivalController();
      c.bootstrap([pub('a')]);
      c.reportScrollPixels(100);
      c.offerIncoming([pub('n1')]);
      c.dismissPending();
      expect(c.pendingCount, 0);
      expect(c.committed.map((p) => p.id), ['a']);
      c.offerIncoming([pub('n1')]);
      expect(c.pendingCount, 0);
    });

    test('pool mock Module 5 : ids uniques', () {
      final ids = HomeIncomingMockData.pool.map((p) => p.id).toSet();
      expect(ids.length, HomeIncomingMockData.pool.length);
    });
  });
}
