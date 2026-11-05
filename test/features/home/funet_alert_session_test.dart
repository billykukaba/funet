import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/data/home_mock_data.dart';
import 'package:funet/features/home/presentation/alerts/funet_alert_session.dart';
import 'package:funet/features/home/presentation/fullscreen/alertes_fullscreen.dart';

void main() {
  final session = FunetAlertSession.instance;

  tearDown(session.clearForTests);

  FunetNotification note({
    String? id,
    String title = 'Nouveau like',
    AlertCategory category = AlertCategory.likes,
    String? actor = 'Aiko',
  }) {
    return FunetNotification(
      id: id,
      title: title,
      body: 'Corps',
      category: category,
      timeAgo: '1 min',
      actorUsername: actor,
    );
  }

  test('une alerte valide a un identifiant stable et se déduplique', () {
    final first = note(id: 'same');
    final copy = note(id: 'same', title: 'Ignoré');
    final other = note(id: 'other');
    final shown = session.dedupe([first, copy, other]);
    expect(shown, hasLength(2));
    expect(shown.first.title, 'Nouveau like');
    expect(session.unreadCount(shown), 2);
  });

  test('un identifiant absent et une relecture ne font pas descendre le compteur', () {
    final items = [note(id: 'a'), note(id: 'b')];
    expect(session.markRead('inconnu', items), isFalse);
    expect(session.unreadCount(items), 2);
    expect(session.markRead('a', items), isTrue);
    expect(session.markRead('a', items), isTrue);
    expect(session.unreadCount(items), 1);
    expect(session.unreadCount(items), greaterThanOrEqualTo(0));
  });

  test('un rafraîchissement conserve la lecture', () {
    final items = [note(id: 'keep')];
    session.markRead('keep', items);
    final refreshed = [note(id: 'keep')];
    expect(session.isRead(refreshed.single), isTrue);
    expect(session.unreadCount(refreshed), 0);
  });

  test('la suggestion locale n’est pas une alerte sociale', () {
    final hint = session.hintFor([note(id: 'social')]);
    expect(hint, isNot(isA<FunetNotification>()));
    expect(hint.message, contains('aucune action n’a été exécutée'));
    expect(hint.message, contains('pas une réponse d’OMNI'));
    expect(hint.unreadCount, 1);
  });

  testWidgets('ouvrir une alerte la marque lue une seule fois', (tester) async {
    final items = [
      note(id: 'tap-me', actor: null),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: AlertesEmbeddedView(
          notificationsOverride: items,
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('alertes-unread-tap-me')), findsOneWidget);
    expect(find.byKey(const Key('funet-alert-omni-hint')), findsNothing);

    await tester.tap(find.byKey(const Key('alertes-tile-tap-me')));
    await tester.pump();
    expect(find.byKey(const Key('alertes-unread-tap-me')), findsNothing);
    expect(session.unreadCount(items), 0);

    await tester.tap(find.byKey(const Key('alertes-tile-tap-me')));
    await tester.pump();
    expect(session.unreadCount(items), 0);
  });
}
