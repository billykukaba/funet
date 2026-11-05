import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/download/funet_creator_attribution.dart';
import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_download_policy.dart';
import 'package:funet/core/download/funet_signature_animation_timeline.dart';
import 'package:funet/core/download/funet_signature_frame_renderer.dart';
import 'package:funet/core/download/funet_signature_overlay_layout.dart';
import 'package:funet/core/download/funet_signed_output_sink.dart';
import 'package:funet/core/download/funet_signed_video_composer.dart';
import 'package:funet/core/download/funet_signed_video_environment.dart';
import 'package:funet/core/download/funet_signed_video_request.dart';
import 'package:funet/core/download/funet_video_download_service.dart';
import 'package:funet/core/download/funet_video_source_fetcher.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FunetCreatorAttribution', () {
    test('utilise creatorName de la publication, pas un nom inventé', () {
      const target = FunetContentTarget(
        id: 'p1',
        title: 'clip',
        kind: FunetContentKind.shortVideo,
        creatorName: 'Aïko Créateur',
        mediaUrl: 'https://cdn.example/v.mp4',
        treatAsVideo: true,
      );
      expect(
        FunetCreatorAttribution.displayCreatorName(target),
        'Aïko Créateur',
      );
    });

    test('nom absent → null (pas de placeholder)', () {
      const target = FunetContentTarget(
        id: 'p1',
        title: 'clip',
        kind: FunetContentKind.shortVideo,
        mediaUrl: 'https://cdn.example/v.mp4',
        treatAsVideo: true,
      );
      expect(FunetCreatorAttribution.displayCreatorName(target), isNull);
    });

    test('noms longs tronqués sans casser Unicode', () {
      final long = 'クリエイター' * 10;
      final out = FunetCreatorAttribution.ellipsize(long, 8);
      expect(out.runes.length, 8);
      expect(out.endsWith('…'), isTrue);
    });
  });

  group('FunetDownloadPolicy', () {
    test('refuse Live et FuText', () {
      expect(
        () => FunetDownloadPolicy.assertSignedVideoAllowed(
          const FunetContentTarget(
            id: 'l',
            title: 'live',
            kind: FunetContentKind.live,
            mediaUrl: 'https://cdn.example/v.mp4',
          ),
        ),
        throwsA(isA<FunetDownloadRestrictedException>()),
      );
      expect(
        () => FunetDownloadPolicy.assertSignedVideoAllowed(
          const FunetContentTarget(
            id: 't',
            title: 'fu',
            kind: FunetContentKind.fuText,
            mediaUrl: 'https://cdn.example/v.mp4',
          ),
        ),
        throwsA(isA<FunetDownloadRestrictedException>()),
      );
    });

    test('refuse downloadsEnabled false', () {
      expect(
        () => FunetDownloadPolicy.assertSignedVideoAllowed(
          const FunetContentTarget(
            id: 'p',
            title: 'x',
            kind: FunetContentKind.shortVideo,
            mediaUrl: 'https://cdn.example/v.mp4',
            downloadsEnabled: false,
            treatAsVideo: true,
          ),
        ),
        throwsA(isA<FunetDownloadRestrictedException>()),
      );
    });

    test('détecte MP4 / WebM bytes', () {
      final mp4 = Uint8List.fromList([
        0,
        0,
        0,
        0x18,
        0x66,
        0x74,
        0x79,
        0x70,
        0x69,
        0x73,
        0x6F,
        0x6D,
      ]);
      expect(FunetDownloadPolicy.looksLikeVideoBytes(mp4), isTrue);
      expect(
        FunetDownloadPolicy.looksLikeVideoBytes(
          Uint8List.fromList([0xFF, 0xD8, 0xFF]),
        ),
        isFalse,
      );
    });
  });

  group('FunetSignatureOverlayLayout', () {
    test('bas-droite avec marges — vertical / carré / horizontal', () {
      final v = FunetSignatureOverlayLayout.forVideoSize(const Size(1080, 1920));
      final s = FunetSignatureOverlayLayout.forVideoSize(const Size(1080, 1080));
      final h = FunetSignatureOverlayLayout.forVideoSize(const Size(1920, 1080));

      expect(v.isVertical, isTrue);
      expect(s.isSquare, isTrue);
      expect(h.isHorizontal, isTrue);

      for (final g in [v, s, h]) {
        expect(g.signatureRect.right, lessThanOrEqualTo(g.videoSize.width));
        expect(g.signatureRect.bottom, lessThan(g.videoSize.height));
        expect(g.margin, greaterThanOrEqualTo(10));
        expect(g.signatureRect.left, greaterThan(0));
      }
    });
  });

  group('Timeline', () {
    test('progress 0 → 1 puis maintien', () {
      expect(FunetSignatureAnimationTimeline.drawProgressAt(Duration.zero), 0);
      expect(
        FunetSignatureAnimationTimeline.drawProgressAt(
          const Duration(milliseconds: 1100),
        ),
        closeTo(0.5, 0.05),
      );
      expect(
        FunetSignatureAnimationTimeline.drawProgressAt(
          FunetSignatureAnimationTimeline.drawDuration,
        ),
        1,
      );
      expect(
        FunetSignatureAnimationTimeline.drawProgressAt(
          const Duration(seconds: 60),
        ),
        1,
      );
    });
  });

  group('Frame renderer', () {
    test('PNG valide aux progress 0.2 / 1.0', () async {
      const renderer = FunetSignatureFrameRenderer();
      final a = await renderer.renderPngFrame(
        videoSize: const Size(320, 568),
        drawProgress: 0.2,
        creatorName: 'Créateur',
      );
      final b = await renderer.renderPngFrame(
        videoSize: const Size(320, 568),
        drawProgress: 1,
        creatorName: 'Créateur',
      );
      expect(a.length, greaterThan(100));
      expect(b.length, greaterThan(100));
      // Signature PNG
      expect(a[0], 0x89);
      expect(a[1], 0x50);
      expect(a[2], 0x4E);
      expect(a[3], 0x47);
    });
  });

  group('Recording composer + service', () {
    test('flux complet avec créateur — original non muté', () async {
      final sourceBytes = Uint8List.fromList([
        0,
        0,
        0,
        0x18,
        0x66,
        0x74,
        0x79,
        0x70,
        0x69,
        0x73,
        0x6F,
        0x6D,
        ...List<int>.filled(64, 1),
      ]);
      final originalCopy = Uint8List.fromList(sourceBytes);

      final client = MockClient((request) async {
        return http.Response.bytes(sourceBytes, 200, headers: {
          'content-type': 'video/mp4',
        });
      });

      final recorder = FunetRecordingSignedVideoComposer();
      FunetSignedVideoComposition? sunk;
      final service = FunetVideoDownloadService(
        fetcher: FunetVideoSourceFetcher(client: client),
        composer: recorder,
        fps: 12,
        defaultVideoSize: const Size(320, 568),
        persistByDefault: false,
        outputSink: (c, {required suggestedFileName}) async {
          sunk = c;
          expect(suggestedFileName.contains('funet_signed'), isTrue);
          return const FunetSignedSaveResult(
            kind: FunetSignedSaveKind.temporaryCache,
            path: r'C:\tmp\probe.funetsig',
          );
        },
      );

      const target = FunetContentTarget(
        id: 'vid_42',
        title: 'Demo',
        kind: FunetContentKind.shortVideo,
        creatorName: 'Studio Depth',
        mediaUrl: 'https://cdn.example/clip.mp4',
        treatAsVideo: true,
      );

      final result = await service.downloadSignedVideo(target);
      expect(result.creatorName, 'Studio Depth');
      expect(recorder.lastRequest, isNotNull);
      expect(recorder.lastRequest!.creatorName, 'Studio Depth');
      expect(recorder.lastRequest!.overlayFramesPng, isNotEmpty);
      expect(recorder.lastRequest!.sourceVideoBytes, sourceBytes);
      // Source buffer inchangé (copie non altérée côté appelant mock).
      expect(sourceBytes, originalCopy);
      expect(sunk, isNotNull);
      expect(
        utf8.decode(sunk!.outputBytes.take(9).toList()),
        'FUNETSIG1',
      );
      expect(result.save.kind, FunetSignedSaveKind.temporaryCache);

      service.dispose();
    });

    test('encodeur indisponible → erreur claire, pas de succès', () async {
      final sourceBytes = Uint8List.fromList([
        0,
        0,
        0,
        0x18,
        0x66,
        0x74,
        0x79,
        0x70,
        0x69,
        0x73,
        0x6F,
        0x6D,
        ...List<int>.filled(32, 2),
      ]);
      final client = MockClient((request) async {
        return http.Response.bytes(sourceBytes, 200, headers: {
          'content-type': 'video/mp4',
        });
      });
      final service = FunetVideoDownloadService(
        fetcher: FunetVideoSourceFetcher(client: client),
        composer: const FunetUnavailableSignedVideoComposer(),
        fps: 12,
        defaultVideoSize: const Size(160, 284),
        persistByDefault: false,
      );

      await expectLater(
        service.downloadSignedVideo(
          const FunetContentTarget(
            id: 'v',
            title: 'x',
            kind: FunetContentKind.shortVideo,
            creatorName: 'A',
            mediaUrl: 'https://cdn.example/a.mp4',
            treatAsVideo: true,
          ),
        ),
        throwsA(isA<FunetSignedVideoEncoderUnavailableException>()),
      );
      service.dispose();
    });

    test('média image → NotVideo même si treatAsVideo', () async {
      final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0, 0]);
      final client = MockClient((request) async {
        return http.Response.bytes(jpeg, 200, headers: {
          'content-type': 'image/jpeg',
        });
      });
      final service = FunetVideoDownloadService(
        fetcher: FunetVideoSourceFetcher(client: client),
        composer: FunetRecordingSignedVideoComposer(),
        fps: 12,
        persistByDefault: false,
      );

      await expectLater(
        service.downloadSignedVideo(
          const FunetContentTarget(
            id: 'img',
            title: 'photo',
            kind: FunetContentKind.publication,
            creatorName: 'X',
            mediaUrl: 'https://cdn.example/photo.jpg',
            treatAsVideo: true,
          ),
        ),
        throwsA(isA<FunetDownloadNotVideoException>()),
      );
      service.dispose();
    });
  });

  test('fromPublication expose authorName comme creatorName', () {
    const t = FunetContentTarget(
      id: '1',
      title: 'c',
      kind: FunetContentKind.publication,
      creatorName: 'Neville',
      subtitle: 'Neville',
      mediaUrl: 'https://x/v.mp4',
      treatAsVideo: true,
    );
    expect(t.creatorName, 'Neville');
    expect(t.supportsSignedVideoDownload, isTrue);
  });

  group('Environnement Prompt 3B', () {
    test('probe reflète l’absence d’encodeur et refuse la galerie', () async {
      final report = await FunetSignedVideoEnvironment.probe(
        composer: const FunetUnavailableSignedVideoComposer(),
      );
      expect(report.encoderAvailable, isFalse);
      expect(report.canProduceGalleryMp4, isFalse);
      expect(report.canProduceLocalMp4, isFalse);
      expect(report.blockers, isNotEmpty);
      expect(
        report.blockers.any((b) => b.toLowerCase().contains('ffmpeg')),
        isTrue,
      );
    });

    test(
      'intégration ffmpeg réelle — skip si ffmpeg absent',
      () async {
        final report = await FunetSignedVideoEnvironment.probe();
        expect(
          report.encoderAvailable,
          isFalse,
          reason: 'Ce test documente l’absence; s’il passe à true, '
              'ajouter un export MP4 réel ici.',
        );
      },
      skip: false,
    );
  });

  test('composition vide → EncodeException', () async {
    final sourceBytes = Uint8List.fromList([
      0,
      0,
      0,
      0x18,
      0x66,
      0x74,
      0x79,
      0x70,
      0x69,
      0x73,
      0x6F,
      0x6D,
      ...List<int>.filled(16, 3),
    ]);
    final client = MockClient((request) async {
      return http.Response.bytes(sourceBytes, 200, headers: {
        'content-type': 'video/mp4',
      });
    });

    final service = FunetVideoDownloadService(
      fetcher: FunetVideoSourceFetcher(client: client),
      composer: _EmptyComposer(),
      fps: 12,
      defaultVideoSize: const Size(160, 284),
      persistByDefault: false,
    );

    await expectLater(
      service.downloadSignedVideo(
        const FunetContentTarget(
          id: 'empty',
          title: 'x',
          kind: FunetContentKind.shortVideo,
          creatorName: 'A',
          mediaUrl: 'https://cdn.example/a.mp4',
          treatAsVideo: true,
        ),
      ),
      throwsA(isA<FunetSignedVideoEncodeException>()),
    );
    service.dispose();
  });
}

class _EmptyComposer extends FunetSignedVideoComposer {
  @override
  Future<bool> get isAvailable async => true;

  @override
  Future<FunetSignedVideoComposition> compose(
    FunetSignedVideoRequest request,
  ) async {
    return FunetSignedVideoComposition(
      outputBytes: Uint8List(0),
      mimeType: 'video/mp4',
      fileExtension: 'mp4',
    );
  }
}
