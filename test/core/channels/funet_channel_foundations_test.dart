import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/channels/funet_channel.dart';
import 'package:funet/core/channels/funet_channel_exceptions.dart';
import 'package:funet/core/channels/funet_channel_repository.dart';
import 'package:funet/core/channels/funet_channel_subscription_store.dart';
import 'package:funet/core/social/funet_social_relation_kind.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/core/widgets/funet_follow_button.dart';
import 'package:funet/core/widgets/funet_follow_controls.dart';
import 'package:funet/features/channels/presentation/channel_profile_page.dart';
import 'package:funet/app/theme/funet_theme.dart';

void main() {
  late LocalFunetChannelRepository repo;
  late FunetChannelSubscriptionStore subs;

  setUp(() {
    repo = LocalFunetChannelRepository.instance;
    repo.clearForTests();
    subs = FunetChannelSubscriptionStore.instance;
    subs.clearForTests();
  });

  group('FunetChannelValidation', () {
    test('accepte un payload minimal valide', () {
      final v = FunetChannelValidation.validate(
        name: 'Studio Nova',
        handle: 'studio_nova',
        description: 'Création visuelle',
        ownerUserId: 'u_1',
      );
      expect(v.isValid, isTrue);
    });

    test('refuse nom vide et handle invalide', () {
      final v = FunetChannelValidation.validate(
        name: ' ',
        handle: 'ab',
        description: '',
        ownerUserId: 'u_1',
      );
      expect(v.isValid, isFalse);
      expect(v.errors.containsKey(FunetChannelValidation.nameKey), isTrue);
      expect(v.errors.containsKey(FunetChannelValidation.handleKey), isTrue);
    });

    test('refuse owner manquant', () {
      final v = FunetChannelValidation.validate(
        name: 'OK',
        handle: 'okhandle',
        description: '',
        ownerUserId: '',
      );
      expect(v.errors[FunetChannelValidation.ownerKey], isNotNull);
    });
  });

  group('LocalFunetChannelRepository', () {
    test('crée une Chaîne liée au propriétaire', () async {
      final channel = await repo.create(
        ownerUserId: 'u_1',
        name: 'Marque Alpha',
        handle: 'marque_alpha',
        description: 'Activité pro',
        category: 'Commerce',
      );
      expect(channel.ownerUserId, 'u_1');
      expect(channel.handle, 'marque_alpha');
      expect(channel.isOwnedBy('u_1'), isTrue);
      expect(channel.isOwnedBy('u_2'), isFalse);
      expect(repo.getById(channel.id), isNotNull);
      expect(repo.listByOwner('u_1'), hasLength(1));
    });

    test('autorise plusieurs Chaînes par propriétaire', () async {
      final a = await repo.create(
        ownerUserId: 'u_1',
        name: 'Chaîne A',
        handle: 'chaine_a_unique',
      );
      final b = await repo.create(
        ownerUserId: 'u_1',
        name: 'Chaîne B',
        handle: 'chaine_b_unique',
      );
      expect(repo.listByOwner('u_1'), hasLength(2));
      expect(a.id, isNot(b.id));
      expect(a.ownerUserId, 'u_1');
      expect(b.ownerUserId, 'u_1');
      expect(a.id, isNot(FunetCurrentUserStore.instance.user.id));
      expect(b.id, isNot(FunetCurrentUserStore.instance.user.id));
    });

    test('renommer une Chaîne ne modifie pas le profil personnel', () async {
      final before = FunetCurrentUserStore.instance.user;
      final channel = await repo.create(
        ownerUserId: before.id,
        name: 'Avant Rename',
        handle: 'rename_isol_h',
      );
      await repo.update(
        channel.copyWith(name: 'Après Rename'),
        actorUserId: before.id,
      );
      final after = FunetCurrentUserStore.instance.user;
      expect(after.id, before.id);
      expect(after.displayName, before.displayName);
      expect(after.username, before.username);
      expect(after.profilePicture, before.profilePicture);
      expect(repo.getById(channel.id)!.name, 'Après Rename');
    });

    test('refuse handle déjà pris', () async {
      await repo.create(
        ownerUserId: 'u_1',
        name: 'One',
        handle: 'taken_handle',
      );
      expect(
        () => repo.create(
          ownerUserId: 'u_1',
          name: 'Two',
          handle: 'taken_handle',
        ),
        throwsA(isA<FunetChannelValidationException>()),
      );
    });

    test('propriétaire peut modifier', () async {
      final created = await repo.create(
        ownerUserId: 'u_1',
        name: 'Avant',
        handle: 'edit_ok_handle',
      );
      final updated = await repo.update(
        created.copyWith(name: 'Après', description: 'MAJ'),
        actorUserId: 'u_1',
      );
      expect(updated.name, 'Après');
      expect(updated.description, 'MAJ');
      expect(repo.getById(created.id)!.name, 'Après');
    });

    test('non-propriétaire ne peut pas modifier', () async {
      final created = await repo.create(
        ownerUserId: 'u_1',
        name: 'Privée',
        handle: 'forbid_edit_h',
      );
      expect(
        () => repo.update(
          created.copyWith(name: 'Hack'),
          actorUserId: 'u_other',
        ),
        throwsA(isA<FunetChannelForbiddenException>()),
      );
      expect(repo.getById(created.id)!.name, 'Privée');
    });

    test('état sans données', () {
      expect(repo.listByOwner('u_1'), isEmpty);
      expect(repo.getById('missing'), isNull);
    });
  });

  group('Abonnement Chaîne vs suivi personnel', () {
    test('libellés Suivre ≠ S\'abonner', () {
      expect(
        FunetFollowLabels.action(
          FunetSocialRelationKind.personalFollow,
          active: false,
        ),
        'Suivre',
      );
      expect(
        FunetFollowLabels.action(
          FunetSocialRelationKind.channelSubscribe,
          active: false,
        ),
        "S'abonner",
      );
      expect(
        FunetFollowLabels.action(
          FunetSocialRelationKind.personalFollow,
          active: true,
        ),
        'Suivi',
      );
      expect(
        FunetFollowLabels.action(
          FunetSocialRelationKind.channelSubscribe,
          active: true,
        ),
        'Abonné',
      );
    });

    test('abonnement mémoire session (pas confondu avec UserProfile)', () async {
      final channel = await repo.create(
        ownerUserId: 'u_1',
        name: 'Sub Ch',
        handle: 'sub_ch_handle',
      );
      expect(
        subs.isSubscribed(viewerUserId: 'u_2', channelId: channel.id),
        isFalse,
      );
      await subs.subscribe(viewerUserId: 'u_2', channelId: channel.id);
      expect(
        subs.isSubscribed(viewerUserId: 'u_2', channelId: channel.id),
        isTrue,
      );
      await subs.subscribe(viewerUserId: 'u_2', channelId: channel.id);
      expect(
        subs.isSubscribed(viewerUserId: 'u_2', channelId: channel.id),
        isTrue,
      );
      await subs.unsubscribe(viewerUserId: 'u_2', channelId: channel.id);
      expect(
        subs.isSubscribed(viewerUserId: 'u_2', channelId: channel.id),
        isFalse,
      );
    });
  });

  group('Distinction UI profil personnel vs Chaîne', () {
    testWidgets(
      'profil personnel (contrôle par défaut) → Suivre, pas S\'abonner',
      (tester) async {
        // UserProfilePage monte des NetworkImage mock → évité ici.
        // Contrat UI inchangé : défaut personalFollow (comme UserProfilePage).
        await tester.pumpWidget(
          MaterialApp(
            theme: FunetTheme.theme,
            home: Scaffold(
              body: FunetFollowControls(
                following: false,
                confirmUnfollow: false,
                onFollowChanged: (_) {},
              ),
            ),
          ),
        );
        expect(find.text('Suivre'), findsOneWidget);
        expect(find.text("S'abonner"), findsNothing);
      },
    );

    testWidgets('ChannelProfilePage affiche badge + S\'abonner pour non-owner',
        (tester) async {
      final channel = await repo.create(
        ownerUserId: 'u_owner_x',
        name: 'Chaîne Test',
        handle: 'chaine_test_ui',
        description: 'Desc publique',
        category: 'Design',
      );

      // Viewer mock = u_1 (FunetCurrentUserStore) ≠ owner.
      expect(FunetCurrentUserStore.instance.user.id, isNot(channel.ownerUserId));

      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: ChannelProfilePage(channelId: channel.id),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Chaîne FUNET'), findsOneWidget);
      expect(find.text('Chaîne Test'), findsOneWidget);
      expect(find.text('Design'), findsOneWidget);
      expect(find.text("S'abonner"), findsOneWidget);
      expect(find.text('Suivre'), findsNothing);
      expect(find.text('Gérer'), findsNothing);
      expect(find.text('Modifier'), findsNothing);
    });

    testWidgets('propriétaire voit Gérer (espace gestion), pas S\'abonner',
        (tester) async {
      final ownerId = FunetCurrentUserStore.instance.user.id;
      final channel = await repo.create(
        ownerUserId: ownerId,
        name: 'Ma Chaîne',
        handle: 'ma_chaine_ui',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: ChannelProfilePage(channelId: channel.id),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Gérer'), findsOneWidget);
      expect(find.text("S'abonner"), findsNothing);
      expect(find.text('Chaîne FUNET'), findsOneWidget);
    });

    testWidgets('état Chaîne introuvable', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: const ChannelProfilePage(channelId: 'ch_missing'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('introuvable'), findsOneWidget);
    });
  });

  group('FunetFollowButton labels', () {
    testWidgets('channelSubscribe affiche S\'abonner', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: FunetTheme.theme,
          home: Scaffold(
            body: FunetFollowButton(
              following: false,
              relationKind: FunetSocialRelationKind.channelSubscribe,
              onPressed: () {},
            ),
          ),
        ),
      );
      expect(find.text("S'abonner"), findsOneWidget);
    });
  });
}
