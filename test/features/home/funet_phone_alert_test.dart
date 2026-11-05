import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/messaging/message_action_service.dart';
import 'package:funet/features/home/presentation/alerts/funet_omni_alert_session_page.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert_demo_card.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert_ingress.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert_poster.dart';

void main() {
  tearDown(FunetPhoneAlertIngress.clearForTests);

  test('le volet ne reçoit pas le texte privé', () async {
    final poster = _RecordingPoster();
    FunetPhoneAlertIngress.poster = poster;
    final alert = FunetPhoneAlert.billyDemonstration();

    final first = await FunetPhoneAlertIngress.deliver(alert);
    final second = await FunetPhoneAlertIngress.deliver(alert);

    expect(first.posted, isTrue);
    expect(first.duplicate, isFalse);
    expect(second.duplicate, isTrue);
    expect(poster.posts, 1);
    expect(poster.last?.privateBody, isNull);
    expect(poster.last?.publicLine, alert.publicLine);
    expect(poster.last!.publicLine.contains(alert.privateBody!), isFalse);
    expect(
      FunetPhoneAlertIngress.inbox[alert.id]?.privateBody,
      alert.privateBody,
    );
  });

  test('OMNI attend l’autorisation avant de lire', () async {
    final controller = FunetOmniAlertController(
      alert: FunetPhoneAlert.billyDemonstration(),
      sendReply: (_) async => const MessageActionResult(
        kind: MessageActionResultKind.success,
        message: 'Message préparé',
      ),
    );

    final start = controller.start();
    expect(start.privateVisible, isFalse);
    expect(start.speech.contains('Je n’ai pas lu'), isTrue);
    expect(start.speech.contains('pas un message reçu'), isFalse);

    final unknown = await controller.hear('quel temps fait-il');
    expect(unknown.privateVisible, isFalse);

    final read = await controller.hear('il a dit quoi ?');
    expect(read.privateVisible, isTrue);
    expect(read.speech.contains('pas un message reçu'), isTrue);
    expect(read.speech.contains('Texte de démonstration'), isTrue);
  });

  test('une réponse dictée cite le texte préparé et ne livre rien', () async {
    String? sent;
    final controller = FunetOmniAlertController(
      alert: FunetPhoneAlert.billyDemonstration(),
      sendReply: (text) async {
        sent = text;
        return const MessageActionResult(
          kind: MessageActionResultKind.success,
          message: 'Message préparé',
        );
      },
    );
    controller.start();

    final step = await controller.hear('Écris-lui on arrive');

    expect(sent, 'on arrive');
    expect(step.phase, FunetOmniAlertPhase.confirming);
    expect(step.privateVisible, isFalse);
    expect(step.speech.contains('on arrive'), isTrue);
    expect(step.speech.contains('préparée'), isTrue);
    expect(step.speech.contains('a été envoyée'), isFalse);
    expect(FunetOmniAlertController.deactivateAfter, const Duration(seconds: 3));
  });

  test('un refus ne lit pas le message', () async {
    final controller = FunetOmniAlertController(
      alert: FunetPhoneAlert.billyDemonstration(),
      sendReply: (_) async => const MessageActionResult(
        kind: MessageActionResultKind.failure,
        message: 'ne devrait pas être appelé',
      ),
    );
    controller.start();
    final step = await controller.hear('ne lis pas');
    expect(step.phase, FunetOmniAlertPhase.closed);
    expect(step.privateVisible, isFalse);
  });

  testWidgets('la session se désactive trois secondes après la réponse', (
    tester,
  ) async {
    String? sent;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => FunetOmniAlertSessionPage(
                      alert: FunetPhoneAlert.billyDemonstration(),
                      speaker: (_) async {},
                      sendReply: (text) async {
                        sent = text;
                        return const MessageActionResult(
                          kind: MessageActionResultKind.success,
                          message: 'Message préparé',
                        );
                      },
                    ),
                  ),
                );
              },
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('funet-omni-alert-private')), findsNothing);
    expect(find.textContaining('Je n’ai pas lu'), findsOneWidget);

    await tester.tap(find.byKey(const Key('funet-omni-alert-authorize')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('funet-omni-alert-private')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('funet-omni-alert-utterance')),
      'écris-lui salut Billy',
    );
    await tester.tap(find.byKey(const Key('funet-omni-alert-submit')));
    await tester.pump();
    await tester.pump();

    expect(sent, 'salut Billy');
    expect(find.textContaining('préparée'), findsOneWidget);
    expect(find.textContaining('salut Billy'), findsWidgets);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('funet-omni-alert-session')), findsNothing);
    expect(find.text('ouvrir'), findsOneWidget);
  });

  testWidgets('notification absente : page honnête, rien n’est lu', (
    tester,
  ) async {
    final key = GlobalKey<NavigatorState>();
    FunetPhoneAlertIngress.navigatorKey = key;
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: key,
        home: const Scaffold(body: Text('accueil')),
      ),
    );

    FunetPhoneAlertIngress.openFromShade('inconnu');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('funet-omni-alert-unavailable')), findsOneWidget);
    expect(find.textContaining('n’a rien lu'), findsOneWidget);
    expect(find.byKey(const Key('funet-omni-alert-private')), findsNothing);
  });

  testWidgets('échec du volet : la démonstration le dit et ouvre OMNI', (
    tester,
  ) async {
    FunetPhoneAlertIngress.poster = _RecordingPoster(posted: false);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FunetPhoneAlertDemoCard(speaker: (_) async {}),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('funet-phone-alert-demo-open')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(
      find.text('Le volet du système n’a pas affiché l’alerte.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('funet-omni-alert-session')), findsOneWidget);
    expect(find.byKey(const Key('funet-omni-alert-private')), findsNothing);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}

class _RecordingPoster implements FunetPhoneAlertPoster {
  _RecordingPoster({this.posted = true});

  final bool posted;
  FunetPhoneAlert? last;
  var posts = 0;

  @override
  Future<void> prepare({required void Function(String id) onOpened}) async {}

  @override
  Future<bool> post(FunetPhoneAlert shade) async {
    last = shade;
    posts += 1;
    return posted;
  }
}
