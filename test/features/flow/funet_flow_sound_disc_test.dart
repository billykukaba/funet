import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/data/flow_mock_data.dart';
import 'package:funet/features/flow/presentation/widgets/flow_clip_view.dart';
import 'package:funet/features/sounds/funet_sound_chip.dart';
import 'package:funet/features/sounds/funet_sound_page.dart';

void main() {
  const disc = ValueKey('funet-flow-sound-disc');

  Future<void> pumpClip(WidgetTester tester, Widget clip) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TickerMode(enabled: false, child: clip),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('un short live sans son n’affiche pas de disque', (tester) async {
    final clip = FlowMockData.shortVideos.firstWhere((c) => c.isShortLive);
    await pumpClip(tester, FlowShortClipView(clip: clip));
    expect(find.byKey(disc), findsNothing);
    expect(find.byType(FunetSoundPage), findsNothing);
  });

  testWidgets('un live n’affiche pas de disque sonore', (tester) async {
    await pumpClip(
      tester,
      FlowLiveClipView(clip: FlowMockData.liveStreams.first),
    );
    expect(find.byKey(disc), findsNothing);
    expect(find.byType(FunetSoundPage), findsNothing);
  });

  testWidgets('un short avec son ouvre la page du son', (tester) async {
    final clip = FlowMockData.shortVideos.firstWhere(
      (c) => c.clipId == 'flow-short-1',
    );
    await pumpClip(tester, FlowShortClipView(clip: clip));
    expect(find.byKey(disc), findsOneWidget);
    await tester.tap(find.byKey(disc));
    await tester.pumpAndSettle();
    expect(find.byType(FunetSoundPage), findsOneWidget);
    expect(find.text('Son original'), findsWidgets);
    expect(find.text('@AikoVibe'), findsWidgets);
  });

  testWidgets('une vidéo longue garde l’accès au son sans disque', (tester) async {
    final clip = FlowMockData.shortVideos.firstWhere((c) => c.isLongVideo);
    await pumpClip(tester, FlowShortClipView(clip: clip));
    expect(find.byKey(disc), findsNothing);
    expect(find.byType(FunetSoundChip), findsOneWidget);
  });
}
