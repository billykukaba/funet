import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/features/publish/models/publish_type.dart';
import 'package:funet/features/publish/presentation/publish_create_page.dart';
import 'package:funet/features/sounds/funet_sound.dart';
import 'package:funet/features/sounds/funet_sound_catalog.dart';
import 'package:funet/features/sounds/funet_sound_chip.dart';
import 'package:funet/core/publications/local_funet_publication_store.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/features/sounds/funet_sound_draft.dart';
import 'package:funet/features/sounds/funet_sound_page.dart';
import 'package:funet/features/sounds/funet_sound_preview.dart';

void main() {
  tearDown(() async {
    FunetSoundCatalog.clearRegisteredForTests();
    FunetSoundDraft.clear();
    LocalFunetPublicationStore.instance.clearForTests();
    await FunetSoundPreviewHub.resetForTests();
  });

  test('son original — auteur réel, pas de titre inventé, droits non établis', () {
    final clip = FlowMockData.shortVideos.firstWhere(
      (c) => c.type == FlowClipType.shortVideo,
    );
    final sound = FunetSoundCatalog.forClip(clip);
    expect(sound, isNotNull);
    expect(sound!.title, 'Son original');
    expect(sound.id, 'original:flow-short-1');
    expect(sound.id.contains(clip.mediaUrl), isFalse);
    expect(sound.creatorLabel, clip.author);
    expect(sound.origin, FunetSoundOrigin.original);
    expect(sound.isDemonstration, isTrue);
    expect(sound.canReuse, isFalse);
    expect(sound.canPreview, isFalse);
    final videos = FunetSoundCatalog.videosFor(sound.id);
    expect(videos, hasLength(1));
    expect(videos.single.id, 'flow-short-1');
    expect(videos.single.mediaUrl, clip.mediaUrl);
    expect(videos.single.author, clip.author);
    expect(videos.single.demonstration, isTrue);
  });

  test('un live ou un short live n’expose pas de son', () {
    final shortLive = FlowMockData.shortVideos.firstWhere((c) => c.isShortLive);
    final live = FlowMockData.liveStreams.first;
    expect(FunetSoundCatalog.forClip(shortLive), isNull);
    expect(FunetSoundCatalog.forClip(live), isNull);
  });

  test('identifiant explicite inconnu — aucun son fabriqué', () {
    final base = FlowMockData.shortVideos.firstWhere(
      (c) => c.type == FlowClipType.shortVideo,
    );
    final clip = FlowClip(
      type: base.type,
      mediaUrl: base.mediaUrl,
      author: base.author,
      caption: base.caption,
      likeLabel: base.likeLabel,
      commentLabel: base.commentLabel,
      soundId: 'introuvable',
    );
    expect(FunetSoundCatalog.forClip(clip), isNull);
  });

  test('même son enregistré — réutilisable seulement si le droit est allowed', () {
    const blocked = FunetSound(
      id: 'sound-shared',
      title: 'Son original',
      creatorLabel: '@AikoVibe',
      origin: FunetSoundOrigin.original,
      reuse: FunetSoundReuse.restricted,
    );
    FunetSoundCatalog.register(blocked);
    final clip = FlowClip(
      type: FlowClipType.shortVideo,
      mediaUrl: 'https://picsum.photos/seed/flow-short-1/1080/1920',
      author: '@AikoVibe',
      caption: 'Future cities',
      likeLabel: '1',
      commentLabel: '1',
      soundId: 'sound-shared',
    );
    final sound = FunetSoundCatalog.forClip(clip);
    expect(sound?.id, 'sound-shared');
    expect(sound?.canReuse, isFalse);
    expect(sound?.canPreview, isFalse);

    FunetSoundCatalog.register(
      const FunetSound(
        id: 'sound-shared',
        title: 'Son original',
        creatorLabel: '@AikoVibe',
        origin: FunetSoundOrigin.original,
        reuse: FunetSoundReuse.allowed,
      ),
    );
    expect(FunetSoundCatalog.forClip(clip)?.canReuse, isTrue);
  });

  test('vidéos associées — pas de doublon de média', () {
    final ids = FunetSoundCatalog.videosFor('original:flow-short-2');
    expect(ids.map((v) => v.mediaUrl).toSet().length, ids.length);
    expect(ids.every((v) => v.author == '@LucaMotion'), isTrue);
  });

  testWidgets('page — pas de réutilisation ni de préécoute sans droits ni fichier', (
    tester,
  ) async {
    const sound = FunetSound(
      id: 'missing-file',
      title: 'Son original',
      creatorLabel: '@AikoVibe',
    );
    await tester.pumpWidget(
      const MaterialApp(home: FunetSoundPage(sound: sound)),
    );
    expect(find.text('Préécoute indisponible'), findsOneWidget);
    expect(find.text('Réutilisation non autorisée'), findsOneWidget);
    expect(find.byKey(const ValueKey('funet-sound-preview')), findsNothing);
    expect(find.byKey(const ValueKey('funet-use-sound')), findsNothing);
  });

  testWidgets('son indisponible — pas de création', (tester) async {
    const sound = FunetSound(
      id: 'gone',
      title: 'Son original',
      availability: FunetSoundAvailability.unavailable,
    );
    await tester.pumpWidget(
      const MaterialApp(home: FunetSoundPage(sound: sound)),
    );
    expect(find.text('Son indisponible'), findsOneWidget);
    expect(find.byKey(const ValueKey('funet-use-sound')), findsNothing);
  });

  testWidgets('utiliser un son autorisé ouvre la création existante', (
    tester,
  ) async {
    const sound = FunetSound(
      id: 'allowed-sound',
      title: 'Son original',
      creatorLabel: '@AikoVibe',
      reuse: FunetSoundReuse.allowed,
    );
    await tester.pumpWidget(
      const MaterialApp(home: FunetSoundPage(sound: sound)),
    );
    await tester.tap(find.byKey(const ValueKey('funet-use-sound')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('funet-create-sound')), findsOneWidget);
    expect(FunetSoundDraft.selected?.id, 'allowed-sound');
    expect(
      tester.widget<PublishCreatePage>(find.byType(PublishCreatePage)).type,
      PublishType.shortVideo,
    );

    await tester.tap(find.text('Retirer le son'));
    await tester.pump();
    expect(FunetSoundDraft.selected, isNull);
    expect(find.byKey(const ValueKey('funet-create-sound')), findsNothing);
  });

  testWidgets('la puce ouvre la page du son', (tester) async {
    const sound = FunetSound(
      id: 'chip',
      title: 'Son original',
      creatorLabel: '@AikoVibe',
    );
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: FunetSoundChip(sound: sound))),
    );
    expect(find.text('Son original · @AikoVibe'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('funet-sound-chip')));
    await tester.pumpAndSettle();
    expect(find.byType(FunetSoundPage), findsOneWidget);
    expect(find.text('Réutilisation non autorisée'), findsOneWidget);
  });

  test('une autre URL de lecture ne change pas l’identifiant du son', () {
    final clip = FlowMockData.shortVideos.firstWhere(
      (c) => c.clipId == 'flow-short-1',
    );
    final moved = FlowClip(
      type: clip.type,
      clipId: clip.clipId,
      mediaUrl: 'https://cdn.example/autre.mp4',
      author: clip.author,
      caption: clip.caption,
      likeLabel: clip.likeLabel,
      commentLabel: clip.commentLabel,
      demonstration: true,
    );
    expect(FunetSoundCatalog.forClip(moved)?.id, FunetSoundCatalog.forClip(clip)?.id);
  });

  test('effacer une autre session ne retire pas le son choisi', () {
    const sound = FunetSound(
      id: 'session-a',
      title: 'Son original',
      reuse: FunetSoundReuse.allowed,
    );
    FunetSoundDraft.select(sound, sessionId: 'session-a');
    FunetSoundDraft.clear(sessionId: 'session-b');
    expect(FunetSoundDraft.selected?.id, 'session-a');
    FunetSoundDraft.clear(sessionId: 'session-a');
    expect(FunetSoundDraft.selected, isNull);
  });

  test('une nouvelle préécoute arrête la précédente', () async {
    final fake = _FakePreview();
    FunetSoundPreviewHub.factory = () => fake;
    await FunetSoundPreviewHub.play('page-a', 'https://example.com/a.mp3');
    await FunetSoundPreviewHub.play('page-b', 'https://example.com/b.mp3');
    expect(fake.stops, 1);
    expect(fake.plays, 2);
    expect(fake.lastSource, 'https://example.com/b.mp3');
  });

  testWidgets('préécoute — lecture, pause, reprise et fermeture', (
    tester,
  ) async {
    final fake = _FakePreview();
    FunetSoundPreviewHub.factory = () => fake;
    const sound = FunetSound(
      id: 'with-file',
      title: 'Son original',
      creatorLabel: '@AikoVibe',
      audioSource: 'https://example.com/son.mp3',
    );
    await tester.pumpWidget(
      const MaterialApp(home: FunetSoundPage(sound: sound)),
    );
    expect(find.byKey(const ValueKey('funet-sound-preview')), findsOneWidget);
    expect(find.text('Préécoute indisponible'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('funet-sound-preview')));
    await tester.pump();
    expect(find.text('Pause'), findsOneWidget);
    expect(fake.plays, 1);

    await tester.tap(find.byKey(const ValueKey('funet-sound-preview')));
    await tester.pump();
    expect(find.text('Reprendre'), findsOneWidget);
    expect(fake.pauses, 1);

    await tester.tap(find.byKey(const ValueKey('funet-sound-preview')));
    await tester.pump();
    expect(find.text('Pause'), findsOneWidget);
    expect(fake.resumes, 1);

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump();
    expect(fake.disposes, 1);
    expect(fake.stops, greaterThanOrEqualTo(1));
  });

  testWidgets('erreur de lecture affichée, pas une lecture réussie', (
    tester,
  ) async {
    final fake = _FakePreview()..failPlay = true;
    FunetSoundPreviewHub.factory = () => fake;
    const sound = FunetSound(
      id: 'bad-file',
      title: 'Son original',
      audioSource: 'https://example.com/casse.mp3',
    );
    await tester.pumpWidget(
      const MaterialApp(home: FunetSoundPage(sound: sound)),
    );
    await tester.tap(find.byKey(const ValueKey('funet-sound-preview')));
    await tester.pump();
    expect(find.textContaining('Lecture impossible'), findsOneWidget);
    expect(find.text('Pause'), findsNothing);
  });

  testWidgets('publier associe le son à la publication locale', (tester) async {
    const sound = FunetSound(
      id: 'allowed-sound',
      title: 'Son original',
      creatorLabel: '@AikoVibe',
      reuse: FunetSoundReuse.allowed,
    );
    await tester.pumpWidget(
      const MaterialApp(home: FunetSoundPage(sound: sound)),
    );
    await tester.tap(find.byKey(const ValueKey('funet-use-sound')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Clip avec ce son');
    await tester.tap(find.text('Publier'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final stored =
        LocalFunetPublicationStore.instance.listBySoundId('allowed-sound');
    expect(stored, hasLength(1));
    expect(stored.single.caption, 'Clip avec ce son');
    expect(
      stored.single.authorName,
      FunetCurrentUserStore.instance.user.displayName,
    );
    final listed = FunetSoundCatalog.videosFor('allowed-sound');
    expect(listed.map((v) => v.id), contains(stored.single.id));
    expect(FunetSoundDraft.selected, isNull);
  });

  testWidgets('un droit retiré bloque la publication et garde le brouillon', (
    tester,
  ) async {
    const sound = FunetSound(
      id: 'allowed-sound',
      title: 'Son original',
      reuse: FunetSoundReuse.allowed,
    );
    await tester.pumpWidget(
      const MaterialApp(home: FunetSoundPage(sound: sound)),
    );
    await tester.tap(find.byKey(const ValueKey('funet-use-sound')));
    await tester.pumpAndSettle();
    FunetSoundCatalog.register(
      const FunetSound(
        id: 'allowed-sound',
        title: 'Son original',
        reuse: FunetSoundReuse.restricted,
      ),
    );
    await tester.tap(find.text('Publier'));
    await tester.pump();
    expect(find.byKey(const ValueKey('funet-create-sound-error')), findsOneWidget);
    expect(
      LocalFunetPublicationStore.instance.listBySoundId('allowed-sound'),
      isEmpty,
    );
    expect(FunetSoundDraft.selected?.id, 'allowed-sound');
  });

  testWidgets('revenir en arrière conserve le son de la session', (tester) async {
    const sound = FunetSound(
      id: 'kept',
      title: 'Son original',
      reuse: FunetSoundReuse.allowed,
    );
    await tester.pumpWidget(
      const MaterialApp(home: FunetSoundPage(sound: sound)),
    );
    await tester.tap(find.byKey(const ValueKey('funet-use-sound')));
    await tester.pumpAndSettle();
    expect(FunetSoundDraft.selected?.id, 'kept');
    final navigator = Navigator.of(
      tester.element(find.byType(PublishCreatePage)),
    );
    navigator.pop();
    await tester.pumpAndSettle();
    expect(FunetSoundDraft.selected?.id, 'kept');
    expect(find.byType(PublishCreatePage), findsNothing);
  });

  testWidgets('publier sans son enregistre localement, sans dire que le fil est à jour', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                PublishCreatePage.open(context, PublishType.fuText),
            child: const Text('ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Note sans son');
    await tester.tap(find.text('Publier'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final stored = LocalFunetPublicationStore.instance.all;
    expect(stored, hasLength(1));
    expect(stored.single.soundId, isNull);
    expect(stored.single.caption, 'Note sans son');
    expect(find.byKey(const ValueKey('funet-create-saved')), findsOneWidget);
    expect(find.textContaining('publié sur FUNET'), findsNothing);
  });

  testWidgets('un son non autorisé ne crée rien et ne confirme pas', (
    tester,
  ) async {
    const sound = FunetSound(
      id: 'unknown-rights',
      title: 'Son original',
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => PublishCreatePage.open(
              context,
              PublishType.shortVideo,
              sound: sound,
            ),
            child: const Text('ouvrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Publier'));
    await tester.pump();

    expect(find.byKey(const ValueKey('funet-create-sound-error')), findsOneWidget);
    expect(find.byKey(const ValueKey('funet-create-saved')), findsNothing);
    expect(find.textContaining('publié sur FUNET'), findsNothing);
    expect(LocalFunetPublicationStore.instance.all, isEmpty);
    expect(FunetSoundDraft.selected?.id, 'unknown-rights');
    expect(find.byType(PublishCreatePage), findsOneWidget);
  });
}

class _FakePreview implements FunetSoundPreviewPlayer {
  int plays = 0;
  int pauses = 0;
  int resumes = 0;
  int stops = 0;
  int disposes = 0;
  String? lastSource;
  var failPlay = false;

  @override
  Future<void> play(String source) async {
    plays += 1;
    lastSource = source;
    if (failPlay) throw StateError('lecture');
  }

  @override
  Future<void> pause() async => pauses += 1;

  @override
  Future<void> resume() async => resumes += 1;

  @override
  Future<void> stop() async => stops += 1;

  @override
  Future<void> dispose() async => disposes += 1;

  @override
  void listenComplete(void Function() onComplete) {}
}
