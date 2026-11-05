import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/data/chat_mock_data.dart';
import 'package:funet/core/models/chat_message.dart';
import 'package:funet/features/chat/presentation/conversation_page.dart';
import 'package:funet/features/chat/presentation/funet_thread_history.dart';

void main() {
  group('historique local', () {
    test('premier lot, lots suivants, fin, ordre et doublons', () {
      final now = DateTime(2026, 1, 10, 12);
      final source = FunetLocalThreadSource(
        userId: 'u',
        pageSize: 4,
        now: now,
      );
      final catalog = source.catalog;
      expect(catalog.map((m) => m.id).toSet().length, catalog.length);
      for (var i = 1; i < catalog.length; i++) {
        expect(
          catalog[i - 1].sentAt.isAfter(catalog[i].sentAt),
          isFalse,
        );
      }

      var page = source.newest();
      expect(page.messages, isNotEmpty);
      expect(page.hasOlder, isTrue);
      expect(page.messages.last.id, 'u-m3');

      final seen = page.messages.map((m) => m.id).toList();
      var steps = 0;
      while (page.hasOlder) {
        page = source.olderThan(seen.first);
        expect(page.messages, isNotEmpty);
        expect(
          page.messages.every((m) => !seen.contains(m.id)),
          isTrue,
        );
        seen.insertAll(0, page.messages.map((m) => m.id));
        steps++;
        expect(steps, lessThan(20));
      }
      expect(seen, catalog.map((m) => m.id).toList());
      final done = source.olderThan(seen.first);
      expect(done.messages, isEmpty);
      expect(done.hasOlder, isFalse);
    });

    test('le catalogue vide n’annonce pas d’historique', () {
      final source = FunetLocalThreadSource(
        userId: 'vide',
        messages: const [],
      );
      final page = source.newest();
      expect(page.messages, isEmpty);
      expect(page.hasOlder, isFalse);
    });

    test('une lecture en échec ne vide pas le lot déjà connu', () {
      final source = FunetLocalThreadSource(
        userId: 'u',
        pageSize: 3,
        now: DateTime(2026, 1, 10),
        failOlder: true,
      );
      final first = source.newest();
      expect(first.messages, isNotEmpty);
      expect(
        () => source.olderThan(first.messages.first.id),
        throwsStateError,
      );
      expect(first.messages, isNotEmpty);
    });

    test('deux lectures simultanées n’en exécutent qu’une', () async {
      final gate = FunetOlderRequest();
      var entered = 0;
      final first = gate.run(() async {
        entered++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return 1;
      });
      final second = gate.run(() async {
        entered++;
        return 2;
      });
      expect(await Future.wait([first, second]), [1, null]);
      expect(entered, 1);
      expect(gate.busy, isFalse);
    });

    test('les trois messages récents restent le fil existant', () {
      const userId = 'fil-existant';
      final source = FunetLocalThreadSource(
        userId: userId,
        now: DateTime.now(),
      );
      final recent = ChatMockData.threadFor(userId);
      final tail = source.catalog.sublist(source.catalog.length - 3);
      expect(tail.map((m) => m.id).toList(), recent.map((m) => m.id).toList());
      expect(
        tail.map((m) => m.text).toList(),
        recent.map((m) => m.text).toList(),
      );
      expect(
        tail.map((m) => m.isMine).toList(),
        recent.map((m) => m.isMine).toList(),
      );
    });
  });

  group('ConversationPage — anciens messages', () {
    testWidgets('un message au milieu reste à la même hauteur après prepend', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(390, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = ScrollController();
      addTearDown(controller.dispose);
      final items = ValueNotifier<List<(String, double)>>([
        for (var i = 0; i < 16; i++) ('row-$i', 80.0),
      ]);
      addTearDown(items.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ValueListenableBuilder<List<(String, double)>>(
              valueListenable: items,
              builder: (context, rows, _) {
                return ListView.builder(
                  controller: controller,
                  itemCount: rows.length,
                  itemBuilder: (_, i) => SizedBox(
                    height: rows[i].$2,
                    child: Text(rows[i].$1),
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final middle = controller.position.maxScrollExtent / 2;
      controller.jumpTo(middle);
      await tester.pumpAndSettle();

      const anchor = 'row-8';
      expect(find.text(anchor), findsOneWidget);
      final before = tester.getTopLeft(find.text(anchor)).dy;
      expect(before, inInclusiveRange(0, 640));

      final beforeMax = controller.position.maxScrollExtent;
      final beforePixels = controller.position.pixels;
      items.value = [('ancien', 200.0), ...items.value];
      await tester.pumpAndSettle();

      final growth = controller.position.maxScrollExtent - beforeMax;
      expect(growth, greaterThan(0));
      funetPreserveScrollAfterPrepend(
        controller,
        previousMaxExtent: beforeMax,
        previousPixels: beforePixels,
      );
      await tester.pump();

      expect(
        controller.position.pixels,
        closeTo(beforePixels + growth, 2),
      );
      expect(find.text(anchor), findsOneWidget);
      final after = tester.getTopLeft(find.text(anchor)).dy;
      expect(after, inInclusiveRange(0, 640));
      expect((after - before).abs(), lessThan(48));
    });

    testWidgets('remonter charge le lot précédent sans perdre les récents', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(400, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final user = ChatMockData.conversations.first.user;
      await tester.pumpWidget(MaterialApp(home: ConversationPage(user: user)));
      await tester.pump();
      await tester.pump();

      final controller = tester
          .widget<ListView>(find.byType(ListView))
          .controller!;
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pump();
      expect(find.text('Parfait, on se retrouve en live.'), findsOneWidget);
      expect(
        find.text(
          'On reprend ici les messages plus anciens de cette conversation.',
        ),
        findsNothing,
      );

      final beforeMax = controller.position.maxScrollExtent;
      controller.jumpTo(0);
      await tester.pump();
      await tester.pump();

      expect(controller.position.pixels, greaterThan(40));
      expect(controller.position.maxScrollExtent, greaterThan(beforeMax + 40));
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pump();
      expect(find.text('Parfait, on se retrouve en live.'), findsOneWidget);
    });

    testWidgets('la fin de l’historique local est indiquée une seule fois', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(400, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final user = ChatMockData.conversations.first.user;
      await tester.pumpWidget(MaterialApp(home: ConversationPage(user: user)));
      await tester.pump();
      await tester.pump();

      var sawEnd = false;
      for (var i = 0; i < 8; i++) {
        final controller = tester
            .widget<ListView>(find.byType(ListView))
            .controller!;
        controller.jumpTo(0);
        await tester.pump();
        await tester.pump();
        if (find
            .byKey(const Key('funet-thread-history-start'))
            .evaluate()
            .isNotEmpty) {
          sawEnd = true;
          break;
        }
      }

      expect(sawEnd, isTrue);
      expect(
        find.byKey(const Key('funet-thread-history-start')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('funet-thread-load-older')), findsNothing);
      expect(
        find.text(
          'On reprend ici les messages plus anciens de cette conversation.',
        ),
        findsOneWidget,
      );
      final controller =
          tester.widget<ListView>(find.byType(ListView)).controller!;
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pump();
      expect(find.text('Parfait, on se retrouve en live.'), findsOneWidget);
    });

    testWidgets('une erreur laisse les messages déjà affichés', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final user = ChatMockData.conversations.first.user;
      await tester.pumpWidget(
        MaterialApp(
          home: ConversationPage(
            user: user,
            threadSource: FunetLocalThreadSource(
              userId: 'panne',
              pageSize: 3,
              failOlder: true,
              messages: [
                for (var i = 0; i < 6; i++)
                  ChatMessage(
                    id: 'panne-$i',
                    text: 'ligne $i',
                    isMine: i.isEven,
                    sentAt: DateTime(2026, 2, 1, i),
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('ligne 5'), findsOneWidget);
      expect(find.text('ligne 0'), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('funet-thread-load-older')));
      await tester.tap(find.byKey(const Key('funet-thread-load-older')));
      await tester.pump();

      expect(find.byKey(const Key('funet-thread-older-error')), findsOneWidget);
      expect(find.text('ligne 5'), findsOneWidget);
      expect(find.text('ligne 0'), findsNothing);
    });

    testWidgets('conversation sans message', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final user = ChatMockData.conversations.first.user;
      await tester.pumpWidget(
        MaterialApp(
          home: ConversationPage(
            user: user,
            threadSource: FunetLocalThreadSource(
              userId: 'vide',
              messages: const [],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Aucun message'), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
    });

    testWidgets('un envoi reste après le chargement des anciens', (tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final user = ChatMockData.conversations.first.user;
      await tester.pumpWidget(MaterialApp(home: ConversationPage(user: user)));
      await tester.pump();
      await tester.pump();

      final controller =
          tester.widget<ListView>(find.byType(ListView)).controller!;
      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'Message de suite');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1000));

      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pump();
      expect(find.text('Message de suite'), findsOneWidget);

      final beforeMax = controller.position.maxScrollExtent;
      controller.jumpTo(0);
      await tester.pump();
      await tester.pump();
      expect(controller.position.maxScrollExtent, greaterThan(beforeMax));

      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pump();
      expect(find.text('Message de suite'), findsOneWidget);
      expect(find.text('Parfait, on se retrouve en live.'), findsOneWidget);
    });
  });
}
