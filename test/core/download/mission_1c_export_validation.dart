import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/download/funet_media_source_fetcher.dart';
import 'package:funet/core/download/funet_photo_download_service.dart';
import 'package:funet/core/download/funet_signature_creator_font.dart';
import 'package:funet/core/download/funet_signed_image_composer.dart';
import 'package:funet/core/download/funet_signed_output_sink.dart';
import 'package:funet/core/interactions/funet_content_target.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Future<Uint8List> _solid({
  required int w,
  required int h,
  required Color color,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()), Paint()..color = color);
  final picture = recorder.endRecording();
  final image = await picture.toImage(w, h);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Mission 1C — export PNG validation lisibilité nom', () async {
    FunetSignatureCreatorFont.debugReset();
    await FunetSignatureCreatorFont.ensureLoaded();
    expect(FunetSignatureCreatorFont.resolvedPath, isNotNull);

    final dir = Directory(
      r'C:\Users\bro jesus\Documents\funet\build\mission_1c_validation',
    );
    await dir.create(recursive: true);

    Future<void> write(String name, Uint8List bytes) async {
      final f = File('${dir.path}${Platform.pathSeparator}$name');
      await f.writeAsBytes(bytes, flush: true);
      // ignore: avoid_print
      print('WROTE:${f.path} BYTES:${bytes.length}');
    }

    // 1) Fond sombre + Mila Craft
    final dark = await FunetSignedImageComposer().compose(
      sourceBytes: await _solid(w: 640, h: 880, color: const Color(0xFF101820)),
      creatorName: 'Mila Craft',
    );
    await write('dark_mila_craft_signed.png', dark.outputBytes);

    // 2) Fond clair + Mila Craft
    final light = await FunetSignedImageComposer().compose(
      sourceBytes: await _solid(w: 640, h: 880, color: const Color(0xFFEAF2F8)),
      creatorName: 'Mila Craft',
    );
    await write('light_mila_craft_signed.png', light.outputBytes);

    // 3) Photo réelle picsum (si fichier 1B présent) sinon HTTP mock via fichier
    final original = File(
      r'C:\Users\bro jesus\Documents\funet\build\mission_1b_validation\p1_mila_craft_original.jpg',
    );
    Uint8List photoBytes;
    if (await original.exists()) {
      photoBytes = await original.readAsBytes();
    } else {
      photoBytes = await _solid(w: 800, h: 1100, color: const Color(0xFFC47850));
    }

    final client = MockClient((request) async {
      return http.Response.bytes(
        photoBytes,
        200,
        headers: {'content-type': 'image/jpeg'},
      );
    });

    final outPath = File(
      '${dir.path}${Platform.pathSeparator}p1_mila_craft_funet_signed.png',
    );
    final service = FunetPhotoDownloadService(
      fetcher: FunetMediaSourceFetcher(client: client),
      persistByDefault: false,
      outputSink: (c, {required suggestedFileName}) async {
        await outPath.writeAsBytes(c.outputBytes, flush: true);
        return FunetSignedSaveResult(
          kind: FunetSignedSaveKind.userDownloadsFolder,
          path: outPath.path,
        );
      },
    );

    final result = await service.downloadSignedPhoto(
      const FunetContentTarget(
        id: 'p1',
        title: 'Street fashion from Lagos at golden hour.',
        kind: FunetContentKind.publication,
        creatorName: 'Mila Craft',
        mediaUrl: 'https://picsum.photos/seed/photo-1/800/1100',
      ),
    );
    expect(result.creatorName, 'Mila Craft');
    // ignore: avoid_print
    print('WROTE:${outPath.path}');
    // ignore: avoid_print
    print('FONT:${FunetSignatureCreatorFont.resolvedPath}');
    service.dispose();
  });
}
