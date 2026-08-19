import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/messaging/funet_chat_media.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_semantic_icon_colors.dart';
import 'package:funet/features/chat/presentation/widgets/funet_chat_media_sheet.dart';

void main() {
  testWidgets('menu médias affiche les 4 actions', (tester) async {
    FunetChatMediaSource? chosen;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                chosen = await showFunetChatMediaSheet(context);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('Médias'), findsOneWidget);
    expect(find.text('Prendre une photo'), findsOneWidget);
    expect(find.text('Enregistrer une vidéo'), findsOneWidget);
    expect(find.text('Choisir une photo dans la galerie'), findsOneWidget);
    expect(find.text('Choisir une vidéo dans la galerie'), findsOneWidget);

    await tester.tap(find.text('Prendre une photo'));
    await tester.pumpAndSettle();

    expect(chosen, FunetChatMediaSource.takePhoto);
  });

  test('capture caméra simulée produit un fichier image', () async {
    final files = await FunetChatMediaService.instance.pick(
      FunetChatMediaSource.takePhoto,
    );
    expect(files, isNotNull);
    expect(files!.length, 1);
    expect(files.first.simulated, isTrue);
    expect(files.first.isImage, isTrue);
    expect(files.first.mimeType, 'image/jpeg');
  });

  test('enregistrement vidéo simulé produit un fichier vidéo', () async {
    final files = await FunetChatMediaService.instance.pick(
      FunetChatMediaSource.recordVideo,
    );
    expect(files, isNotNull);
    expect(files!.first.simulated, isTrue);
    expect(files.first.isVideo, isTrue);
  });

  test('icône caméra premium est définie', () {
    expect(FunetSymbols.cameraAlt, isNotNull);
    expect(FunetSemanticIconColors.camera, const Color(0xFF4DD0E1));
  });
}
