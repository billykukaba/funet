import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/channels/funet_channel_repository.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/navigation/profile_navigation.dart';
import 'package:funet/core/publications/funet_publication_auth.dart';
import 'package:funet/core/publications/funet_publication_identity.dart';
import 'package:funet/core/publications/local_funet_publication_store.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/features/channels/presentation/channel_profile_page.dart';
import 'package:funet/features/publish/presentation/widgets/funet_post_composer.dart';

void main() {
  setUp(() {
    LocalFunetChannelRepository.instance.clearForTests();
    LocalFunetPublicationStore.instance.clearForTests();
  });

  group('Publication author model', () {
    test('legacy personal publication stays valid (defaults)', () {
      const post = Publication(
        id: 'legacy_1',
        authorName: 'NovaPulse',
        authorAvatar: 'https://example.com/a.png',
        type: PublicationType.fuText,
        caption: 'Hello',
        mediaUrl: '',
        likes: 1,
        comments: 0,
        shares: 0,
        views: 10,
      );
      expect(post.authorKind, PublicationAuthorKind.personal);
      expect(post.channelId, isNull);
      expect(post.isPersonalAuthor, isTrue);
      expect(post.isChannelAuthor, isFalse);
    });

    test('new personal publication keeps personal behaviour', () {
      final post = Publication.withAuthor(
        id: 'p1',
        authorName: 'NovaPulse',
        authorAvatar: 'https://example.com/a.png',
        type: PublicationType.fuText,
        caption: 'Perso',
        mediaUrl: '',
        likes: 0,
        comments: 0,
        shares: 0,
        views: 0,
        authorKind: PublicationAuthorKind.personal,
        authorUserId: 'u_1',
      );
      expect(post.isPersonalAuthor, isTrue);
      expect(post.authorUserId, 'u_1');
      expect(post.channelId, isNull);
    });

    test('publication can identify a Channel as author', () {
      final post = Publication.withAuthor(
        id: 'p2',
        authorName: 'Tech Pulse',
        authorAvatar: 'https://example.com/c.png',
        type: PublicationType.fuText,
        caption: 'Chaîne',
        mediaUrl: '',
        likes: 0,
        comments: 0,
        shares: 0,
        views: 0,
        authorKind: PublicationAuthorKind.channel,
        authorUserId: 'u_1',
        channelId: 'ch_tech',
      );
      expect(post.isChannelAuthor, isTrue);
      expect(post.channelId, 'ch_tech');
      expect(
        FunetPublicationIdentity.authorKindBadgeLabel(post),
        'Chaîne',
      );
    });

    test('contradictory attribution is rejected', () {
      expect(
        () => Publication.validateAuthorAttribution(
          authorKind: PublicationAuthorKind.personal,
          channelId: 'ch_x',
        ),
        throwsA(isA<PublicationAuthorAttributionException>()),
      );
      expect(
        () => Publication.validateAuthorAttribution(
          authorKind: PublicationAuthorKind.channel,
          channelId: null,
        ),
        throwsA(isA<PublicationAuthorAttributionException>()),
      );
      expect(
        () => Publication.withAuthor(
          id: 'bad',
          authorName: 'X',
          authorAvatar: '',
          type: PublicationType.fuText,
          caption: '',
          mediaUrl: '',
          likes: 0,
          comments: 0,
          shares: 0,
          views: 0,
          authorKind: PublicationAuthorKind.personal,
          channelId: 'ch_no',
        ),
        throwsA(isA<PublicationAuthorAttributionException>()),
      );
    });
  });

  group('FunetPublicationAuth', () {
    test('unknown channel is refused', () {
      expect(
        () => FunetPublicationAuth.requireCanPublishAsChannel(
          actorUserId: 'u_1',
          channelId: 'missing',
        ),
        throwsA(isA<FunetPublicationAuthException>()),
      );
    });

    test('unauthorized user cannot publish as channel', () async {
      final channel = await LocalFunetChannelRepository.instance.create(
        ownerUserId: 'u_owner',
        name: 'Owned',
        handle: 'ownedchan',
      );
      expect(
        FunetPublicationAuth.canPublishAsChannel(
          actorUserId: 'u_1',
          channelId: channel.id,
        ),
        isFalse,
      );
      expect(
        () => FunetPublicationAuth.requireCanPublishAsChannel(
          actorUserId: 'u_1',
          channelId: channel.id,
        ),
        throwsA(isA<FunetPublicationAuthException>()),
      );
    });

    test('owner can publish as channel', () async {
      final channel = await LocalFunetChannelRepository.instance.create(
        ownerUserId: 'u_1',
        name: 'Mine',
        handle: 'minechan',
      );
      expect(
        FunetPublicationAuth.canPublishAsChannel(
          actorUserId: 'u_1',
          channelId: channel.id,
        ),
        isTrue,
      );
    });

    test('inactive channel cannot be used to publish', () async {
      final channel = await LocalFunetChannelRepository.instance.create(
        ownerUserId: 'u_1',
        name: 'Inactive Pub',
        handle: 'inactivepub',
      );
      await LocalFunetChannelRepository.instance.update(
        channel.copyWith(isActive: false),
        actorUserId: 'u_1',
      );
      expect(
        FunetPublicationAuth.canPublishAsChannel(
          actorUserId: 'u_1',
          channelId: channel.id,
        ),
        isFalse,
      );
      expect(
        () => LocalFunetPublicationStore.instance.createFromComposer(
          text: 'should fail',
          channelId: channel.id,
          actorUserId: 'u_1',
        ),
        throwsA(isA<FunetPublicationAuthException>()),
      );
    });
  });

  group('LocalFunetPublicationStore', () {
    test('creates personal publication with personal identity', () async {
      final post =
          await LocalFunetPublicationStore.instance.createFromComposer(
        text: 'Hello personal',
        actorUserId: 'u_1',
      );
      expect(post.isPersonalAuthor, isTrue);
      expect(post.authorUserId, 'u_1');
      expect(post.authorName, FunetCurrentUserStore.instance.user.displayName);
      expect(post.channelId, isNull);
    });

    test('creates channel publication with channel identity', () async {
      final channel = await LocalFunetChannelRepository.instance.create(
        ownerUserId: 'u_1',
        name: 'Tech Zone',
        handle: 'techzone',
      );
      final post =
          await LocalFunetPublicationStore.instance.createFromComposer(
        text: 'Hello channel',
        channelId: channel.id,
        actorUserId: 'u_1',
      );
      expect(post.isChannelAuthor, isTrue);
      expect(post.channelId, channel.id);
      expect(post.authorName, 'Tech Zone');
      expect(
        FunetPublicationIdentity.isPersonalCurrentUser(
          post,
          FunetCurrentUserStore.instance.user,
        ),
        isFalse,
      );
    });

    test('channel profile filter excludes personal publications', () async {
      final channel = await LocalFunetChannelRepository.instance.create(
        ownerUserId: 'u_1',
        name: 'Only Ch',
        handle: 'onlych',
      );
      await LocalFunetPublicationStore.instance.createFromComposer(
        text: 'personal only',
        actorUserId: 'u_1',
      );
      await LocalFunetPublicationStore.instance.createFromComposer(
        text: 'channel only',
        channelId: channel.id,
        actorUserId: 'u_1',
      );
      final forChannel =
          LocalFunetPublicationStore.instance.listByChannelId(channel.id);
      expect(forChannel, hasLength(1));
      expect(forChannel.single.caption, 'channel only');
      expect(forChannel.single.isChannelAuthor, isTrue);
    });

    test('two channels keep distinct publication attribution', () async {
      final a = await LocalFunetChannelRepository.instance.create(
        ownerUserId: 'u_1',
        name: 'Tech',
        handle: 'techattr',
      );
      final b = await LocalFunetChannelRepository.instance.create(
        ownerUserId: 'u_1',
        name: 'Gaming',
        handle: 'gamingattr',
      );
      expect(a.id, isNot(b.id));
      expect(a.ownerUserId, b.ownerUserId);

      final pubA = await LocalFunetPublicationStore.instance.createFromComposer(
        text: 'post tech',
        channelId: a.id,
        actorUserId: 'u_1',
      );
      final pubB = await LocalFunetPublicationStore.instance.createFromComposer(
        text: 'post gaming',
        channelId: b.id,
        actorUserId: 'u_1',
      );
      expect(pubA.channelId, a.id);
      expect(pubB.channelId, b.id);
      expect(
        LocalFunetPublicationStore.instance.listByChannelId(a.id).single.caption,
        'post tech',
      );
      expect(
        LocalFunetPublicationStore.instance.listByChannelId(b.id).single.caption,
        'post gaming',
      );
    });

    test('same display name does not make channel pub personal', () async {
      final me = FunetCurrentUserStore.instance.user;
      final channel = await LocalFunetChannelRepository.instance.create(
        ownerUserId: me.id,
        name: me.displayName, // même libellé volontaire
        handle: 'sameasperson',
      );
      final post = await LocalFunetPublicationStore.instance.createFromComposer(
        text: 'not personal despite name',
        channelId: channel.id,
        actorUserId: me.id,
      );
      expect(post.authorName, me.displayName);
      expect(post.isChannelAuthor, isTrue);
      expect(
        FunetPublicationIdentity.isPersonalCurrentUser(post, me),
        isFalse,
      );
    });
  });

  group('FunetPostComposer identity UI', () {
    testWidgets('defaults to personal; selector only if channel owned',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: FunetPostComposer())),
      );
      await tester.pumpAndSettle();

      // Sans Chaîne : pas de sélecteur.
      expect(find.byKey(const Key('composer_identity_selector')), findsNothing);

      final state = tester.state<FunetPostComposerState>(
        find.byType(FunetPostComposer),
      );
      expect(state.isPersonalIdentityForTest, isTrue);
      expect(state.selectedChannelIdForTest, isNull);

      await LocalFunetChannelRepository.instance.create(
        ownerUserId: FunetCurrentUserStore.instance.user.id,
        name: 'Sport Live',
        handle: 'sportlive',
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('composer_identity_selector')), findsOneWidget);
      expect(find.text('Mon compte personnel'), findsOneWidget);
      expect(state.isPersonalIdentityForTest, isTrue);
    });

    testWidgets('personal publish path still works via store', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: FunetPostComposer())),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'Publication perso test',
      );
      await tester.pump();

      // Parcours personnel : identité inchangée, store enregistre.
      final state = tester.state<FunetPostComposerState>(
        find.byType(FunetPostComposer),
      );
      expect(state.isPersonalIdentityForTest, isTrue);

      final post =
          await LocalFunetPublicationStore.instance.createFromComposer(
        text: 'Publication perso test',
        actorUserId: FunetCurrentUserStore.instance.user.id,
      );
      expect(post.isPersonalAuthor, isTrue);
      expect(
        LocalFunetPublicationStore.instance
            .listPersonalByUserId('u_1')
            .any((p) => p.caption == 'Publication perso test'),
        isTrue,
      );
    });
  });

  group('ChannelProfilePage publications', () {
    testWidgets('does not show personal pubs as channel pubs', (tester) async {
      final channel = await LocalFunetChannelRepository.instance.create(
        ownerUserId: 'u_1',
        name: 'Profile Ch',
        handle: 'profilech',
      );
      await LocalFunetPublicationStore.instance.createFromComposer(
        text: 'ceci est personnel',
        actorUserId: 'u_1',
      );
      await LocalFunetPublicationStore.instance.createFromComposer(
        text: 'ceci est chaine',
        channelId: channel.id,
        actorUserId: 'u_1',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChannelProfilePage(channelId: channel.id),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('ceci est chaine'), findsOneWidget);
      expect(find.text('ceci est personnel'), findsNothing);
      expect(find.text('Chaîne'), findsWidgets);
    });

    testWidgets('empty state when no channel publications', (tester) async {
      final channel = await LocalFunetChannelRepository.instance.create(
        ownerUserId: 'u_1',
        name: 'Empty Ch',
        handle: 'emptych',
      );
      await LocalFunetPublicationStore.instance.createFromComposer(
        text: 'only personal',
        actorUserId: 'u_1',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChannelProfilePage(channelId: channel.id),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Aucune publication de Chaîne pour l’instant.'),
        findsOneWidget,
      );
      expect(find.text('only personal'), findsNothing);
    });

    testWidgets('inactive channel is not shown as public profile',
        (tester) async {
      final channel = await LocalFunetChannelRepository.instance.create(
        ownerUserId: 'u_1',
        name: 'Gone Public',
        handle: 'gonepublic',
      );
      await LocalFunetChannelRepository.instance.update(
        channel.copyWith(isActive: false),
        actorUserId: 'u_1',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ChannelProfilePage(channelId: channel.id),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Cette Chaîne est introuvable ou inactive.'),
        findsOneWidget,
      );
      expect(find.text('Gone Public'), findsNothing);
    });
  });

  group('ProfileNavigation author routing', () {
    testWidgets('channel publication opens channel public profile',
        (tester) async {
      final channel = await LocalFunetChannelRepository.instance.create(
        ownerUserId: 'u_1',
        name: 'Nav Channel',
        handle: 'navchannel',
      );
      final post = await LocalFunetPublicationStore.instance.createFromComposer(
        text: 'nav post',
        channelId: channel.id,
        actorUserId: 'u_1',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: TextButton(
                  onPressed: () =>
                      ProfileNavigation.openPublication(context, post),
                  child: const Text('open-author'),
                ),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('open-author'));
      await tester.pumpAndSettle();

      expect(find.byType(ChannelProfilePage), findsOneWidget);
      expect(find.text('Nav Channel'), findsWidgets);
      expect(find.text('nav post'), findsOneWidget); // pub Chaîne sur son profil
    });
  });
}
