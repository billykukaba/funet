import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/data/profile_mock_data.dart';
import 'package:funet/core/models/post_models.dart';
import 'package:funet/core/models/profile_content_item.dart';
import 'package:funet/core/models/user_profile.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/features/profile/presentation/profile_content_kinds.dart';
import 'package:funet/features/profile/presentation/user_profile_page.dart';
import 'package:funet/features/profile/presentation/widgets/profile_content_grid.dart';

const _kTinyPngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

final Uint8List _png =
    Uri.parse('data:image/png;base64,$_kTinyPngBase64').data!.contentAsBytes();

class _MockHttpClient implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.isSetter ? null : super.noSuchMethod(invocation);
}

class _MockRequest implements HttpClientRequest {
  @override
  HttpHeaders get headers => _MockHeaders();

  @override
  Future<HttpClientResponse> close() async => _MockResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.isSetter ? null : super.noSuchMethod(invocation);
}

class _MockHeaders implements HttpHeaders {
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _MockHttpClient();
}

class _MockResponse extends Stream<List<int>> implements HttpClientResponse {
  @override
  int get statusCode => 200;

  @override
  int get contentLength => _png.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([_png]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final user = FunetCurrentUserStore.instance.user;

  setUpAll(() {
    HttpOverrides.global = _TestHttpOverrides();
  });

  tearDownAll(() {
    HttpOverrides.global = null;
  });

  test('les publications de NovaPulse viennent du fil, pas d’une grille inventée', () {
    final publications = ProfileMockData.publicationsFor(user);
    final visibilities = ProfileMockData.visibilitesFor(user);

    expect(publications.map((item) => item.id), ['p3', 'ann-long']);
    expect(visibilities.map((item) => item.id), ['ann-long', 'p3']);
    expect(
      publications.map((item) => item.type),
      [PublicationType.fuText, PublicationType.discovert],
    );
    expect(publications.length, isNot(user.followersCount));
    expect(publications.length, isNot(user.likesCount));
  });

  test('les quatre catégories séparent contenus, Futexte, lives et statuts', () {
    final contenus = profileContenusFor(user);
    final futextes = profileFuTexteFor(user);
    final lives = profileLivesFor(user);
    final statuts = profileStatutsFor(user);

    expect(contenus, isEmpty);
    expect(futextes.map((item) => item.id), ['p3']);
    expect(futextes.single.type, PublicationType.fuText);
    expect(lives.map((item) => item.id), ['live-01']);
    expect(lives.single.title, 'Fusion keynote — en direct');
    expect(statuts.map((item) => item.id), ['status-u_1']);
    expect(statuts.single.title, 'Votre statut');

    final shown = [
      ...contenus.map((item) => item.id),
      ...futextes.map((item) => item.id),
      ...lives.map((item) => item.id),
      ...statuts.map((item) => item.id),
    ];
    expect(shown.where((id) => id == 'ann-long'), isEmpty);
    expect(shown.where((id) => id == 'p3').length, 1);
    expect(shown.where((id) => id == 'live-01').length, 1);
  });

  test('une vidéo ou un Futexte qui mentionne un live ne devient pas un live', () {
    final aiko = ProfileMockData.userForUsername('aikovibe');
    expect(aiko, isNotNull);
    final contenus = profileContenusFor(aiko!);
    final futextes = profileFuTexteFor(aiko);
    final lives = profileLivesFor(aiko);

    expect(contenus.map((item) => item.id), contains('p2'));
    expect(contenus.map((item) => item.id), contains('flow-short-1'));
    expect(contenus.map((item) => item.type), isNot(contains(PublicationType.fuText)));
    expect(futextes.map((item) => item.id), contains('p3c'));
    expect(lives.map((item) => item.id), ['live-02']);
    expect(lives.map((item) => item.id), isNot(contains('p3c')));
    expect(lives.map((item) => item.id), isNot(contains('p2')));
  });

  test('un auteur absent du fil conserve la grille de démonstration', () {
    final absent = UserProfile(
      id: 'u_absent',
      username: 'absentcreator',
      bio: 'Profil sans publication dans le fil.',
      profilePicture: 'https://picsum.photos/seed/absent/200',
      coverImage: 'https://picsum.photos/seed/absent-cover/200',
      followersCount: 0,
      likesCount: 0,
      country: '',
      city: '',
      online: false,
      messagingPrivacy: MessagingPrivacy.public,
      achievements: const [],
      subscriptionType: SubscriptionType.free,
      createdAt: DateTime.utc(2024, 1, 1),
    );
    final publications = ProfileMockData.publicationsFor(absent);
    expect(publications, hasLength(6));
    expect(publications.every((item) => item.id.startsWith('pub-')), isTrue);
    expect(ProfileMockData.visibilitesFor(absent), hasLength(6));
    expect(ProfileMockData.feedPublicationCount(absent), 0);
    expect(profileContenusFor(absent), isEmpty);
    expect(profileFuTexteFor(absent), isEmpty);
    expect(profileLivesFor(absent), isEmpty);
    expect(profileStatutsFor(absent), isEmpty);
  });

  testWidgets('une catégorie sans contenu affiche l’état vide', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ProfileContentGrid(
          items: <ProfileContentItem>[],
          emptyMessage: 'Aucune publication dans cette catégorie.',
        ),
      ),
    );

    expect(find.byKey(const Key('profile-content-empty')), findsOneWidget);
    expect(find.text('Aucune publication dans cette catégorie.'), findsOneWidget);
  });

  testWidgets('le profil filtre les types présents et garde les compteurs', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 2200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: FunetTheme.theme,
        home: UserProfilePage(user: user),
      ),
    );
    await tester.pump();

    expect(find.text('Modifier le profil'), findsOneWidget);
    expect(find.text('Abonnés'), findsOneWidget);
    expect(find.text('Likes'), findsOneWidget);
    expect(find.text('Pubs'), findsOneWidget);
    expect(find.text('Publications'), findsNothing);
    expect(find.text('Visibilités'), findsNothing);
    expect(find.text('Contenus'), findsOneWidget);
    expect(find.text('Futexte'), findsOneWidget);
    expect(find.text('Lives'), findsOneWidget);
    expect(find.text('Statut'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('profile-stat-publications'))).data,
      '2',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('profile-stat-followers'))).data,
      '10.5K',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('profile-stat-likes'))).data,
      '432.8K',
    );
    expect(find.text('Aucune photo ni vidéo pour le moment.'), findsOneWidget);
    expect(find.textContaining('Virality follows'), findsNothing);
    expect(find.text('Horizon 2030 Summit'), findsNothing);

    await tester.tap(find.byKey(const Key('profile-shelf-fuTexte')));
    await tester.pump();
    expect(find.textContaining('Virality follows'), findsOneWidget);
    expect(find.text('Horizon 2030 Summit'), findsNothing);
    expect(find.text('Fusion keynote — en direct'), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const Key('profile-stat-publications'))).data,
      '2',
    );

    await tester.tap(find.byKey(const Key('profile-shelf-lives')));
    await tester.pump();
    expect(find.text('Fusion keynote — en direct'), findsOneWidget);
    expect(find.textContaining('extrait Short Live'), findsNothing);
    expect(find.textContaining('Virality follows'), findsNothing);

    await tester.tap(find.byKey(const Key('profile-shelf-statut')));
    await tester.pump();
    expect(find.text('Votre statut'), findsOneWidget);
    expect(find.text('Fusion keynote — en direct'), findsNothing);
    expect(find.textContaining('Virality follows'), findsNothing);

    await tester.tap(find.byKey(const Key('profile-shelf-contenus')));
    await tester.pump();
    expect(find.text('Aucune photo ni vidéo pour le moment.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('profile-shelf-fuTexte')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('profile-shelf-lives')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('profile-shelf-statut')));
    await tester.pump();
    expect(find.text('Votre statut'), findsOneWidget);
    expect(find.textContaining('Virality follows'), findsNothing);
  });
}
