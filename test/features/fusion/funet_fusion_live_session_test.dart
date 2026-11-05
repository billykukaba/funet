import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/features/flow/presentation/funet_fusion_live_badge.dart';
import 'package:funet/features/flow/presentation/funet_fusion_live_prepare_page.dart';
import 'package:funet/features/flow/presentation/funet_fusion_live_session.dart';
import 'package:funet/features/flow/presentation/live_fusion_page.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';
import 'package:funet/features/home/presentation/invitations/funet_invitations_page.dart';

void main() {
  final repo = LocalMessageInvitationRepository.instance;
  final sessions = FunetFusionLiveSessions.instance;

  tearDown(sessions.clearForTests);

  MessageInvitation liveInvite({
    required String id,
    DateTime? expiresAt,
    MessageInvitationStatus status = MessageInvitationStatus.pending,
  }) {
    return MessageInvitation(
      id: id,
      senderId: 'host-$id',
      senderName: 'Hote $id',
      senderAvatar: '',
      receiverId: 'me',
      type: MessageInvitationType.fusionLive,
      preview: 'Direct $id',
      status: status,
      expiresAt: expiresAt,
      demonstration: true,
    );
  }

  test('une invitation Fusion classique n’ouvre pas de session Fusion Live', () async {
    final classic = MessageInvitation(
      id: 'inv-classic-not-live',
      senderId: 'classic-host',
      senderName: 'Classic Host',
      senderAvatar: '',
      receiverId: 'me',
      type: MessageInvitationType.fusion,
      preview: 'Fusion classique',
    );
    await repo.create(classic);
    final accepted = await repo.accept(classic.id);
    expect(
      () => sessions.beginFromAccepted(accepted),
      throwsA(isA<MessageInvitationTransitionException>()),
    );
    expect(sessions.forInvitation(classic.id), isNull);
    expect(accepted.fusionJoinCode, isNotNull);
    expect(accepted.isFusionLive, isFalse);
  });

  test('accepter un Fusion Live prépare une seule session, sans passer en direct', () async {
    final invite = liveInvite(id: 'inv-live-accept');
    await repo.create(invite);
    final accepted = await repo.accept(invite.id);
    final first = sessions.beginFromAccepted(accepted);
    final second = sessions.beginFromAccepted(await repo.accept(invite.id));
    expect(first.id, second.id);
    expect(first.phase, FunetFusionLivePhase.preparation);
    expect(first.showsOnAir, isFalse);
    expect(accepted.sessionId, first.id);
  });

  test('un refus n’ouvre pas de direct et bloque l’acceptation', () async {
    final invite = liveInvite(id: 'inv-live-decline');
    await repo.create(invite);
    await repo.decline(invite.id);
    await repo.decline(invite.id);
    expect(
      () => repo.accept(invite.id),
      throwsA(isA<MessageInvitationTransitionException>()),
    );
    expect(sessions.forInvitation(invite.id), isNull);
  });

  test('une invitation expirée ou annulée ne démarre pas de direct', () async {
    final expired = liveInvite(
      id: 'inv-live-expired',
      expiresAt: DateTime.now().subtract(const Duration(minutes: 5)),
    );
    await repo.create(expired);
    expect(
      () => repo.accept(expired.id),
      throwsA(isA<MessageInvitationTransitionException>()),
    );
    expect(
      repo.allFor('me').firstWhere((i) => i.id == expired.id).status,
      MessageInvitationStatus.expired,
    );

    final cancelled = liveInvite(id: 'inv-live-cancel');
    await repo.create(cancelled);
    await repo.cancel(cancelled.id);
    expect(
      () => repo.accept(cancelled.id),
      throwsA(isA<MessageInvitationTransitionException>()),
    );
    expect(sessions.forInvitation(cancelled.id), isNull);
  });

  test('une session terminée ignore une confirmation tardive', () async {
    final invite = liveInvite(id: 'inv-live-late');
    await repo.create(invite);
    final session = sessions.beginFromAccepted(await repo.accept(invite.id));
    expect(sessions.connect(session.id), isTrue);
    expect(sessions.confirmLive(session.id), isTrue);
    expect(session.showsOnAir, isTrue);
    expect(sessions.end(session.id), isTrue);
    expect(sessions.confirmLive(session.id), isFalse);
    expect(session.phase, FunetFusionLivePhase.ended);
    expect(sessions.connect(session.id), isFalse);
  });

  test('un échec sort de la connexion sans rester bloqué', () async {
    final invite = liveInvite(id: 'inv-live-fail');
    await repo.create(invite);
    final session = sessions.beginFromAccepted(await repo.accept(invite.id));
    sessions.connect(session.id);
    expect(
      sessions.fail(session.id, 'La connexion n’a pas abouti.'),
      isTrue,
    );
    expect(session.phase, FunetFusionLivePhase.error);
    expect(session.showsOnAir, isFalse);
    expect(sessions.end(session.id), isTrue);
    expect(sessions.fail(session.id, 'trop tard'), isFalse);
  });

  testWidgets('le badge EN DIRECT n’apparaît qu’en phase live', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: FunetFusionLiveOnAirBadge(phase: FunetFusionLivePhase.preparation),
      ),
    );
    expect(find.text('EN DIRECT'), findsNothing);
    expect(find.byKey(const ValueKey('funet-fusion-live-on-air')), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(
        home: FunetFusionLiveOnAirBadge(phase: null),
      ),
    );
    expect(find.text('Démonstration'), findsOneWidget);
    expect(find.text('EN DIRECT'), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(
        home: FunetFusionLiveOnAirBadge(phase: FunetFusionLivePhase.live),
      ),
    );
    expect(find.text('EN DIRECT'), findsOneWidget);
    expect(find.byKey(const ValueKey('funet-fusion-live-on-air')), findsOneWidget);
  });

  testWidgets('accepter un Fusion Live ouvre la préparation, pas le direct', (
    tester,
  ) async {
    await repo.create(
      MessageInvitation(
        id: 'inv-live-ui',
        senderId: 'ui-live-host',
        senderName: 'Hote Live Unique',
        senderAvatar: '',
        receiverId: 'me',
        type: MessageInvitationType.fusionLive,
        preview: 'Invitation Fusion Live UI',
        demonstration: true,
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: FunetInvitationsPage(initialFilter: InvitationFilter.fusionLive),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fusion Live'), findsWidgets);
    expect(find.text('Hote Live Unique'), findsOneWidget);
    await tester.ensureVisible(find.text('Hote Live Unique'));
    await tester.pumpAndSettle();

    final columns = find.ancestor(
      of: find.text('Hote Live Unique'),
      matching: find.byType(Column),
    );
    Finder? acceptButton;
    final columnCount = columns.evaluate().length;
    for (var i = 0; i < columnCount; i++) {
      final candidate = find.descendant(
        of: columns.at(i),
        matching: find.widgetWithText(FilledButton, 'Accepter'),
      );
      if (candidate.evaluate().length == 1) {
        acceptButton = candidate;
        break;
      }
    }
    expect(acceptButton, isNotNull);
    await tester.tap(acceptButton!);
    await tester.pumpAndSettle();

    expect(find.byType(FunetFusionLivePreparePage), findsOneWidget);
    expect(find.byType(FusionSetupPage), findsNothing);
    expect(find.text('Préparation'), findsWidgets);
    expect(find.text('EN DIRECT'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('funet-fusion-live-connect')));
    await tester.pump();
    expect(find.text('Connexion en cours'), findsOneWidget);
    expect(find.text('EN DIRECT'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('funet-fusion-live-fail')));
    await tester.pump();
    expect(find.text('Erreur'), findsWidgets);
    expect(find.text('EN DIRECT'), findsNothing);
    expect(find.text('Réessayer'), findsNothing);
  });

  Future<void> pumpSession(
    WidgetTester tester,
    String sessionId,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FunetFusionLivePreparePage(sessionId: sessionId),
      ),
    );
    await tester.pump();
  }

  testWidgets('la préparation reste une préparation, sans lecteur', (tester) async {
    final invite = liveInvite(id: 'inv-live-prep-view');
    await repo.create(invite);
    final session = sessions.beginFromAccepted(await repo.accept(invite.id));
    await pumpSession(tester, session.id);

    expect(find.text('Préparation'), findsWidgets);
    expect(find.text('EN DIRECT'), findsNothing);
    expect(find.byKey(const ValueKey('funet-fusion-live-on-air')), findsNothing);
    expect(find.byKey(const ValueKey('funet-fusion-live-no-source')), findsNothing);
    expect(
      find.textContaining('Démonstration locale'),
      findsOneWidget,
    );
    expect(find.text('Démarrer la connexion'), findsOneWidget);
    expect(sessions.byId(session.id)!.phase, FunetFusionLivePhase.preparation);
  });

  testWidgets('la connexion en cours ne confirme pas le direct', (tester) async {
    final invite = liveInvite(id: 'inv-live-connecting-view');
    await repo.create(invite);
    final session = sessions.beginFromAccepted(await repo.accept(invite.id));
    sessions.connect(session.id);
    await pumpSession(tester, session.id);

    expect(find.text('Connexion en cours'), findsOneWidget);
    expect(find.text('EN DIRECT'), findsNothing);
    expect(find.byKey(const ValueKey('funet-fusion-live-on-air')), findsNothing);
    expect(find.textContaining('n’est pas disponible'), findsOneWidget);
    expect(session.phase, FunetFusionLivePhase.connecting);
  });

  testWidgets('un direct confirmé sans source n’affiche pas le badge rouge', (
    tester,
  ) async {
    final invite = liveInvite(id: 'inv-live-confirmed-view');
    await repo.create(invite);
    final session = sessions.beginFromAccepted(await repo.accept(invite.id));
    expect(sessions.connect(session.id), isTrue);
    expect(sessions.confirmLive(session.id), isTrue);
    await pumpSession(tester, session.id);

    expect(find.text('Direct confirmé'), findsOneWidget);
    expect(find.text('Flux vidéo indisponible'), findsOneWidget);
    expect(find.text('EN DIRECT'), findsNothing);
    expect(find.byKey(const ValueKey('funet-fusion-live-on-air')), findsNothing);
    expect(find.text('Lecture'), findsNothing);
    expect(find.text('Pause'), findsNothing);
  });

  testWidgets('une session terminée ne ressemble pas à un direct actif', (
    tester,
  ) async {
    final invite = liveInvite(id: 'inv-live-ended-view');
    await repo.create(invite);
    final session = sessions.beginFromAccepted(await repo.accept(invite.id));
    sessions.connect(session.id);
    sessions.confirmLive(session.id);
    sessions.end(session.id);
    expect(sessions.confirmLive(session.id), isFalse);
    await pumpSession(tester, session.id);

    expect(find.text('Terminé'), findsWidgets);
    expect(find.text('EN DIRECT'), findsNothing);
    expect(find.text('Flux vidéo indisponible'), findsNothing);
    expect(find.byKey(const ValueKey('funet-fusion-live-back')), findsOneWidget);
    expect(find.text('Démarrer la connexion'), findsNothing);
  });

  testWidgets('l’erreur est claire et ne propose pas de réessayer à vide', (
    tester,
  ) async {
    final invite = liveInvite(id: 'inv-live-error-view');
    await repo.create(invite);
    final session = sessions.beginFromAccepted(await repo.accept(invite.id));
    sessions.connect(session.id);
    sessions.fail(session.id, 'La connexion n’a pas abouti. Aucun flux n’a été ouvert.');
    await pumpSession(tester, session.id);

    expect(find.text('Erreur'), findsWidgets);
    expect(find.textContaining('Aucun flux n’a été ouvert.'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
    expect(find.text('EN DIRECT'), findsNothing);
    expect(find.text('Fermer la session'), findsOneWidget);
  });

  testWidgets('une session indisponible ou absente propose le retour', (
    tester,
  ) async {
    final invite = liveInvite(id: 'inv-live-missing-view');
    await repo.create(invite);
    final session = sessions.beginFromAccepted(await repo.accept(invite.id));
    expect(sessions.markUnavailable(session.id), isTrue);
    await pumpSession(tester, session.id);
    expect(find.text('Indisponible'), findsWidgets);
    expect(find.text('EN DIRECT'), findsNothing);
    expect(find.byKey(const ValueKey('funet-fusion-live-back')), findsOneWidget);

    await pumpSession(tester, 'session-absente');
    expect(find.text('Cette session est introuvable.'), findsOneWidget);
    expect(find.text('EN DIRECT'), findsNothing);
    expect(sessions.byId('session-absente'), isNull);
  });

  testWidgets('le retour ne crée pas une seconde session', (tester) async {
    final invite = liveInvite(id: 'inv-live-nav-back');
    await repo.create(invite);
    final session = sessions.beginFromAccepted(await repo.accept(invite.id));

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => FunetFusionLivePreparePage.open(
              context,
              sessionId: session.id,
            ),
            child: const Text('ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
    expect(find.byType(FunetFusionLivePreparePage), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(FunetFusionLivePreparePage), findsNothing);
    expect(sessions.forInvitation(invite.id)!.id, session.id);
    expect(sessions.byId(session.id)!.phase, FunetFusionLivePhase.preparation);
  });

  testWidgets('la mosaïque de démonstration ne prétend pas être un direct', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LiveFusionPage()));
    await tester.pump();

    expect(find.text('Démonstration'), findsWidgets);
    expect(find.text('EN DIRECT'), findsNothing);
    expect(find.byKey(const ValueKey('funet-fusion-live-on-air')), findsNothing);
    expect(find.textContaining('changement automatique'), findsNothing);
    expect(find.text('+9'), findsNothing);
    expect(
      find.textContaining('Aucun direct n’est confirmé'),
      findsOneWidget,
    );
  });
}
