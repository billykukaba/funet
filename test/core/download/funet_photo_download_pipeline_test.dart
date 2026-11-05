import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/download/funet_download_exceptions.dart';
import 'package:funet/core/download/funet_download_policy.dart';
import 'package:funet/core/download/funet_media_kind.dart';
import 'package:funet/core/download/funet_media_source_fetcher.dart';
import 'package:funet/core/download/funet_photo_download_service.dart';
import 'package:funet/core/download/funet_signature_creator_font.dart';
import 'package:funet/core/download/funet_signature_frame_renderer.dart';
import 'package:funet/core/download/funet_signature_overlay_layout.dart';
import 'package:funet/core/download/funet_signed_download_router.dart';
import 'package:funet/core/download/funet_signed_image_composer.dart';
import 'package:funet/core/download/funet_signed_output_sink.dart';
import 'package:funet/core/download/funet_signed_video_composer.dart';
import 'package:funet/core/download/funet_signed_video_request.dart';
import 'package:funet/core/download/funet_video_download_service.dart';
import 'package:funet/core/download/funet_video_source_fetcher.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Future<Uint8List> _solidPng({
  required int width,
  required int height,
  Color color = const Color(0xFF206080),
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
    Paint()..color = color,
  );
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

Future<ui.Image> _decode(Uint8List png) async {
  final codec = await ui.instantiateImageCodec(png);
  final frame = await codec.getNextFrame();
  codec.dispose();
  return frame.image;
}

Future<bool> _bottomRightDiffers(Uint8List a, Uint8List b) async {
  final ia = await _decode(a);
  final ib = await _decode(b);
  try {
    expect(ia.width, ib.width);
    expect(ia.height, ib.height);
    final ba = await ia.toByteData(format: ui.ImageByteFormat.rawRgba);
    final bb = await ib.toByteData(format: ui.ImageByteFormat.rawRgba);
    expect(ba, isNotNull);
    expect(bb, isNotNull);
    final wa = ia.width;
    final ha = ia.height;
    // Zone bas-droite (~18 % × 18 %) où vit la signature.
    final x0 = (wa * 0.72).floor();
    final y0 = (ha * 0.78).floor();
    var diffs = 0;
    for (var y = y0; y < ha; y++) {
      for (var x = x0; x < wa; x++) {
        final i = (y * wa + x) * 4;
        for (var c = 0; c < 4; c++) {
          if (ba!.getUint8(i + c) != bb!.getUint8(i + c)) {
            diffs++;
            break;
          }
        }
      }
    }
    return diffs > 40;
  } finally {
    ia.dispose();
    ib.dispose();
  }
}

/// Stats d’encre dans la bande du nom (bas de la zone signature).
Future<({int bright, int dark, int varied})> _nameBandInk(
  Uint8List png,
) async {
  final img = await _decode(png);
  try {
    final bd = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    expect(bd, isNotNull);
    final w = img.width;
    final h = img.height;
    final geo = FunetSignatureOverlayLayout.forVideoSize(
      Size(w.toDouble(), h.toDouble()),
    );
    final band = geo.creatorRect.inflate(4);
    final x0 = band.left.floor().clamp(0, w - 1);
    final y0 = band.top.floor().clamp(0, h - 1);
    final x1 = band.right.ceil().clamp(0, w);
    final y1 = band.bottom.ceil().clamp(0, h);
    var bright = 0;
    var dark = 0;
    final seen = <int>{};
    for (var y = y0; y < y1; y++) {
      for (var x = x0; x < x1; x++) {
        final i = (y * w + x) * 4;
        final r = bd!.getUint8(i);
        final g = bd.getUint8(i + 1);
        final b = bd.getUint8(i + 2);
        final a = bd.getUint8(i + 3);
        if (a < 8) continue;
        final lum = (0.299 * r + 0.587 * g + 0.114 * b).round();
        seen.add(lum ~/ 8);
        if (lum >= 180) bright++;
        if (lum <= 80) dark++;
      }
    }
    return (bright: bright, dark: dark, varied: seen.length);
  } finally {
    img.dispose();
  }
}

Future<int> _pixelDiffCount(Uint8List a, Uint8List b) async {
  final ia = await _decode(a);
  final ib = await _decode(b);
  try {
    final ba = await ia.toByteData(format: ui.ImageByteFormat.rawRgba);
    final bb = await ib.toByteData(format: ui.ImageByteFormat.rawRgba);
    var diffs = 0;
    final n = ba!.lengthInBytes;
    for (var i = 0; i < n; i += 4) {
      if (ba.getUint8(i) != bb!.getUint8(i) ||
          ba.getUint8(i + 1) != bb.getUint8(i + 1) ||
          ba.getUint8(i + 2) != bb.getUint8(i + 2)) {
        diffs++;
      }
    }
    return diffs;
  } finally {
    ia.dispose();
    ib.dispose();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    FunetSignatureCreatorFont.debugReset();
    await FunetSignatureCreatorFont.ensureLoaded();
  });

  group('FunetDownloadPolicy — images', () {
    test('détecte PNG / JPEG / WebP bytes', () {
      expect(
        FunetDownloadPolicy.looksLikeImageBytes(
          Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
        ),
        isTrue,
      );
      expect(
        FunetDownloadPolicy.looksLikeImageBytes(
          Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]),
        ),
        isTrue,
      );
      expect(
        FunetDownloadPolicy.looksLikeImageBytes(
          Uint8List.fromList([
            0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50,
          ]),
        ),
        isTrue,
      );
    });

    test('classifie sans se fier uniquement à l’extension', () async {
      final png = await _solidPng(width: 32, height: 32);
      expect(
        FunetDownloadPolicy.classifyFetchedMedia(
          bytes: png,
          mimeType: 'application/octet-stream',
          mediaUrl: 'https://cdn.example/asset.bin',
        ),
        FunetMediaKind.image,
      );
    });

    test('refuse Live / FuText pour photo', () {
      expect(
        () => FunetDownloadPolicy.assertSignedPhotoAllowed(
          const FunetContentTarget(
            id: 'l',
            title: 'live',
            kind: FunetContentKind.live,
            mediaUrl: 'https://cdn.example/p.png',
          ),
        ),
        throwsA(isA<FunetDownloadRestrictedException>()),
      );
    });
  });

  group('Nom créateur — lisibilité raster', () {
    test('police système chargée (évite Ahem / tofu)', () async {
      expect(FunetSignatureCreatorFont.isLoaded, isTrue);
      // Sur Windows de validation : Segoe/Arial doit être résolu.
      expect(
        FunetSignatureCreatorFont.resolvedPath,
        isNotNull,
        reason: 'Sans police réelle, flutter_test utilise Ahem (rectangles).',
      );
    });

    test('Mila Craft — bande nom avec encre claire + scrim sombre', () async {
      final source = await _solidPng(
        width: 480,
        height: 640,
        color: const Color(0xFF88AACC),
      );
      final signed = await FunetSignedImageComposer().compose(
        sourceBytes: source,
        creatorName: 'Mila Craft',
      );
      final ink = await _nameBandInk(signed.outputBytes);
      expect(ink.bright, greaterThan(80), reason: 'glyphes / texte clair');
      expect(ink.dark, greaterThan(80), reason: 'scrim sombre sous le nom');
      expect(ink.varied, greaterThan(6), reason: 'pas une grille Ahem uniforme');
    });

    test('nom long / accents / unicode vs absents — pixels distincts', () async {
      final source = await _solidPng(
        width: 520,
        height: 520,
        color: const Color(0xFF142028),
      );
      final none = await FunetSignedImageComposer().compose(sourceBytes: source);
      final mila = await FunetSignedImageComposer().compose(
        sourceBytes: source,
        creatorName: 'Mila Craft',
      );
      final long = await FunetSignedImageComposer().compose(
        sourceBytes: source,
        creatorName: 'Jean-Baptiste Créateur Extraordinaire',
      );
      final accents = await FunetSignedImageComposer().compose(
        sourceBytes: source,
        creatorName: 'Amélie Dupont',
      );
      final unicode = await FunetSignedImageComposer().compose(
        sourceBytes: source,
        creatorName: '佐藤美咲',
      );

      expect(await _pixelDiffCount(none.outputBytes, mila.outputBytes), greaterThan(200));
      expect(await _pixelDiffCount(mila.outputBytes, long.outputBytes), greaterThan(100));
      expect(await _pixelDiffCount(mila.outputBytes, accents.outputBytes), greaterThan(100));
      // Unicode : si glyphes absents de Segoe, au moins scrim / ellipsis diffèrent.
      expect(await _pixelDiffCount(none.outputBytes, unicode.outputBytes), greaterThan(50));

      final milaInk = await _nameBandInk(mila.outputBytes);
      final noneInk = await _nameBandInk(none.outputBytes);
      expect(milaInk.bright, greaterThan(noneInk.bright));
    });

    test('portrait / carré / paysage + clair / sombre', () async {
      final cases = <(int, int, Color, String)>[
        (360, 640, const Color(0xFFE8F0F8), 'Mila Craft'),
        (480, 480, const Color(0xFF101820), 'Mila Craft'),
        (640, 360, const Color(0xFFF5E6D3), 'Amélie'),
        (400, 700, const Color(0xFF0A1218), 'Neville Kukaba'),
      ];
      for (final c in cases) {
        final source = await _solidPng(width: c.$1, height: c.$2, color: c.$3);
        final signed = await FunetSignedImageComposer().compose(
          sourceBytes: source,
          creatorName: c.$4,
        );
        final ink = await _nameBandInk(signed.outputBytes);
        // Fond clair : moins de pixels « bright » hors glyphes ; scrim sombre requis.
        expect(ink.dark, greaterThan(30), reason: 'scrim ${c.$1}x${c.$2}');
        expect(ink.varied, greaterThan(5), reason: 'variété ${c.$1}x${c.$2}');
        expect(
          ink.bright + ink.dark,
          greaterThan(80),
          reason: 'encre totale ${c.$1}x${c.$2}',
        );
        expect(signed.width, c.$1);
        expect(signed.height, c.$2);
      }
    });
  });

  group('FunetSignedImageComposer', () {
    test('PNG valide → PNG signé avec signature intégrée', () async {
      final source = await _solidPng(width: 240, height: 320);
      final composer = FunetSignedImageComposer();
      final out = await composer.compose(
        sourceBytes: source,
        creatorName: 'Billy Kukaba',
      );

      expect(out.mimeType, 'image/png');
      expect(out.fileExtension, 'png');
      expect(out.outputBytes.length, greaterThan(100));
      expect(out.outputBytes[0], 0x89);
      expect(out.outputBytes[1], 0x50);
      expect(out.width, 240);
      expect(out.height, 320);
      expect(out.outputBytes, isNot(equals(source)));
      expect(await _bottomRightDiffers(source, out.outputBytes), isTrue);
    });

    test('créateur absent → pas de nom inventé, signature présente', () async {
      final source = await _solidPng(width: 200, height: 200);
      final withName = await FunetSignedImageComposer().compose(
        sourceBytes: source,
        creatorName: 'Neville',
      );
      final noName = await FunetSignedImageComposer().compose(
        sourceBytes: source,
      );
      expect(noName.outputBytes, isNot(equals(source)));
      expect(noName.outputBytes, isNot(equals(withName.outputBytes)));
      expect(await _bottomRightDiffers(source, noName.outputBytes), isTrue);
    });

    test('proportions portrait / carré / paysage', () async {
      for (final size in [
        (180, 320),
        (256, 256),
        (320, 180),
      ]) {
        final source = await _solidPng(width: size.$1, height: size.$2);
        final out = await FunetSignedImageComposer().compose(
          sourceBytes: source,
          creatorName: 'A',
        );
        expect(out.width, size.$1);
        expect(out.height, size.$2);
        expect(await _bottomRightDiffers(source, out.outputBytes), isTrue);
      }
    });

    test('photo invalide → DecodeException', () async {
      await expectLater(
        FunetSignedImageComposer().compose(
          sourceBytes: Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8]),
        ),
        throwsA(isA<FunetSignedImageDecodeException>()),
      );
    });

    test('fichier vide → DecodeException', () async {
      await expectLater(
        FunetSignedImageComposer().compose(sourceBytes: Uint8List(0)),
        throwsA(isA<FunetSignedImageDecodeException>()),
      );
    });

    test('échec rendu signature → EncodeException', () async {
      final source = await _solidPng(width: 64, height: 64);
      final composer = FunetSignedImageComposer(renderer: _ThrowingRenderer());
      await expectLater(
        composer.compose(sourceBytes: source),
        throwsA(isA<FunetSignedImageEncodeException>()),
      );
    });
  });

  group('FunetPhotoDownloadService', () {
    test('flux complet PNG — octets signés, pas l’original', () async {
      final source = await _solidPng(width: 160, height: 220);
      FunetSignedVideoComposition? sunk;
      final client = MockClient((request) async {
        return http.Response.bytes(source, 200, headers: {
          'content-type': 'image/png',
        });
      });

      final service = FunetPhotoDownloadService(
        fetcher: FunetMediaSourceFetcher(client: client),
        persistByDefault: false,
        outputSink: (c, {required suggestedFileName}) async {
          sunk = c;
          expect(suggestedFileName.endsWith('_funet_signed.png'), isTrue);
          return const FunetSignedSaveResult(
            kind: FunetSignedSaveKind.browserDownload,
          );
        },
      );

      final result = await service.downloadSignedPhoto(
        const FunetContentTarget(
          id: 'photo_1',
          title: 'Vue',
          kind: FunetContentKind.publication,
          creatorName: 'Studio Depth',
          mediaUrl: 'https://cdn.example/shot.png',
        ),
      );

      expect(result.creatorName, 'Studio Depth');
      expect(result.composition.mimeType, 'image/png');
      expect(sunk, isNotNull);
      expect(sunk!.outputBytes, isNot(equals(source)));
      expect(await _bottomRightDiffers(source, sunk!.outputBytes), isTrue);
      service.dispose();
    });

    test('erreur réseau', () async {
      final client = MockClient((request) async {
        throw Exception('socket hang up');
      });
      final service = FunetPhotoDownloadService(
        fetcher: FunetMediaSourceFetcher(client: client),
        persistByDefault: false,
      );
      await expectLater(
        service.downloadSignedPhoto(
          const FunetContentTarget(
            id: 'n',
            title: 'x',
            kind: FunetContentKind.publication,
            mediaUrl: 'https://cdn.example/a.png',
          ),
        ),
        throwsA(isA<FunetDownloadFetchException>()),
      );
      service.dispose();
    });

    test('contenu interdit au téléchargement', () async {
      final service = FunetPhotoDownloadService(persistByDefault: false);
      await expectLater(
        service.downloadSignedPhoto(
          const FunetContentTarget(
            id: 'live',
            title: 'live',
            kind: FunetContentKind.live,
            mediaUrl: 'https://cdn.example/a.png',
          ),
        ),
        throwsA(isA<FunetDownloadRestrictedException>()),
      );
      await expectLater(
        service.downloadSignedPhoto(
          const FunetContentTarget(
            id: 'off',
            title: 'x',
            kind: FunetContentKind.publication,
            mediaUrl: 'https://cdn.example/a.png',
            downloadsEnabled: false,
          ),
        ),
        throwsA(isA<FunetDownloadRestrictedException>()),
      );
      service.dispose();
    });
  });

  group('Router + non-régression vidéo', () {
    test('URL photo → pipeline photo', () async {
      final source = await _solidPng(width: 96, height: 96);
      final client = MockClient((request) async {
        return http.Response.bytes(source, 200, headers: {
          'content-type': 'image/png',
        });
      });
      final router = FunetSignedDownloadRouter(
        mediaFetcher: FunetMediaSourceFetcher(client: client),
        persistByDefault: false,
        outputSink: (c, {required suggestedFileName}) async {
          return const FunetSignedSaveResult(kind: FunetSignedSaveKind.none);
        },
      );
      final result = await router.downloadSigned(
        const FunetContentTarget(
          id: 'p',
          title: 'photo',
          kind: FunetContentKind.publication,
          creatorName: 'A',
          mediaUrl: 'https://cdn.example/p.png',
        ),
      );
      expect(result.isPhoto, isTrue);
      expect(result.composition.fileExtension, 'png');
      router.dispose();
    });

    test('pipeline vidéo inchangé (recording composer)', () async {
      final sourceBytes = Uint8List.fromList([
        0, 0, 0, 0x18, 0x66, 0x74, 0x79, 0x70, 0x69, 0x73, 0x6F, 0x6D,
        ...List<int>.filled(32, 1),
      ]);
      final client = MockClient((request) async {
        return http.Response.bytes(sourceBytes, 200, headers: {
          'content-type': 'video/mp4',
        });
      });
      final recorder = FunetRecordingSignedVideoComposer();
      final router = FunetSignedDownloadRouter(
        videoService: FunetVideoDownloadService(
          fetcher: FunetVideoSourceFetcher(client: client),
          composer: recorder,
          fps: 12,
          defaultVideoSize: const Size(160, 284),
          persistByDefault: false,
        ),
        persistByDefault: false,
      );
      final result = await router.downloadSigned(
        const FunetContentTarget(
          id: 'v',
          title: 'clip',
          kind: FunetContentKind.shortVideo,
          creatorName: 'Studio',
          mediaUrl: 'https://cdn.example/c.mp4',
          treatAsVideo: true,
        ),
      );
      expect(result.isPhoto, isFalse);
      expect(recorder.lastRequest, isNotNull);
      expect(result.composition.fileExtension, 'funetsig');
      router.dispose();
    });

    test('service vidéo refuse toujours une image (pas de secours silencieux)',
        () async {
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
}

class _ThrowingRenderer extends FunetSignatureFrameRenderer {
  @override
  Future<Uint8List> renderPngFrame({
    required Size videoSize,
    required double drawProgress,
    String? creatorName,
    bool showGlow = true,
  }) async {
    throw StateError('signature render failed');
  }
}
