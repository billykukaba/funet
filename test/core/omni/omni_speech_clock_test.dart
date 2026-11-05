import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/omni/omni_speech_clock.dart';
import 'package:funet/core/omni/widgets/omni_face_avatar.dart';

/// Simulated clock only. Positions are injected the same way
/// AudioPlayer.onPositionChanged calls the clock. This file does not open a
/// speaker: the widget harness has no audioplayers implementation
/// (MissingPluginException on xyz.luan/audioplayers.global).
void main() {
  group('simulated player positions', () {
  const cues = [
    OmniVisemeCue(tMs: 0, viseme: 'rest'),
    OmniVisemeCue(tMs: 40, viseme: 'M'),
    OmniVisemeCue(tMs: 80, viseme: 'O'),
    OmniVisemeCue(tMs: 120, viseme: 'rest'),
  ];

  test('playback has not started, so the mouth stays closed', () {
    final clock = OmniSpeechClock();
    clock.arm(cues, duration: const Duration(milliseconds: 160));
    expect(clock.started, isFalse);
    expect(clock.viseme, isEmpty);
    clock.dispose();
  });

  test('a position selects the cue at that t_ms', () {
    final clock = OmniSpeechClock();
    clock.arm(cues, duration: const Duration(milliseconds: 160));
    final token = clock.token;
    clock.onPosition(const Duration(milliseconds: 80), token: token);
    expect(clock.started, isTrue);
    expect(clock.playing, isTrue);
    expect(clock.viseme, 'O');
    clock.onPosition(const Duration(milliseconds: 40), token: token);
    expect(clock.viseme, 'M');
    clock.dispose();
  });

  test('a late position jumps to the cue for that time', () {
    final clock = OmniSpeechClock();
    clock.arm(cues, duration: const Duration(milliseconds: 200));
    clock.onPosition(const Duration(milliseconds: 39), token: clock.token);
    expect(clock.viseme, 'rest');
    clock.onPosition(const Duration(milliseconds: 100), token: clock.token);
    expect(clock.viseme, 'O');
    clock.dispose();
  });

  test('the end of the clip closes the mouth', () {
    final clock = OmniSpeechClock();
    clock.arm(cues, duration: const Duration(milliseconds: 160));
    final token = clock.token;
    clock.onPosition(const Duration(milliseconds: 80), token: token);
    clock.onPosition(const Duration(milliseconds: 160), token: token);
    expect(clock.viseme, isEmpty);
    clock.onCompleted(token: token);
    expect(clock.finished, isTrue);
    expect(clock.playing, isFalse);
    expect(clock.viseme, isEmpty);
    clock.dispose();
  });

  test('an interrupt drops the schedule and ignores a late position', () {
    final clock = OmniSpeechClock();
    clock.arm(cues, duration: const Duration(milliseconds: 160));
    final token = clock.token;
    clock.onPosition(const Duration(milliseconds: 80), token: token);
    clock.interrupt();
    expect(clock.interrupted, isTrue);
    expect(clock.viseme, isEmpty);
    expect(clock.playing, isFalse);
    clock.onPosition(const Duration(milliseconds: 120), token: token);
    expect(clock.viseme, isEmpty);
    clock.dispose();
  });

  test('a new schedule after an interrupt does not replay the old one', () {
    final clock = OmniSpeechClock();
    clock.arm(cues, duration: const Duration(milliseconds: 160));
    final first = clock.token;
    clock.onPosition(const Duration(milliseconds: 80), token: first);
    clock.interrupt();
    clock.arm(const [OmniVisemeCue(tMs: 0, viseme: 'A')], duration: const Duration(milliseconds: 80));
    final second = clock.token;
    expect(second, isNot(first));
    clock.onPosition(const Duration(milliseconds: 80), token: first);
    expect(clock.viseme, isEmpty);
    clock.onPosition(const Duration(milliseconds: 0), token: second);
    expect(clock.viseme, 'A');
    clock.dispose();
  });

  test('a new voice schedule replaces the previous one mid-playback', () {
    final clock = OmniSpeechClock();
    clock.arm(cues, duration: const Duration(milliseconds: 160));
    final first = clock.token;
    clock.onPosition(const Duration(milliseconds: 80), token: first);
    expect(clock.viseme, 'O');
    clock.arm(
      const [
        OmniVisemeCue(tMs: 0, viseme: 'E'),
        OmniVisemeCue(tMs: 40, viseme: 'U'),
      ],
      duration: const Duration(milliseconds: 80),
    );
    final second = clock.token;
    expect(second, isNot(first));
    expect(clock.viseme, isEmpty);
    clock.onPosition(const Duration(milliseconds: 40), token: first);
    expect(clock.viseme, isEmpty);
    clock.onPosition(const Duration(milliseconds: 40), token: second);
    expect(clock.viseme, 'U');
    clock.onCompleted(token: second);
    expect(clock.finished, isTrue);
    expect(clock.viseme, isEmpty);
    clock.dispose();
  });

  test('a silent calendar stays on rest and then closes', () {
    final clock = OmniSpeechClock();
    clock.arm(
      const [
        OmniVisemeCue(tMs: 0, viseme: 'rest'),
        OmniVisemeCue(tMs: 40, viseme: 'rest'),
      ],
      duration: const Duration(milliseconds: 80),
    );
    clock.onPosition(const Duration(milliseconds: 40), token: clock.token);
    expect(clock.viseme, 'rest');
    clock.onCompleted(token: clock.token);
    expect(clock.viseme, isEmpty);
    clock.dispose();
  });

  test('invalid audio never opens the mouth', () {
    final clock = OmniSpeechClock();
    expect(clock.holdsMouth, isFalse);
    expect(clock.viseme, isEmpty);
    clock.onPosition(const Duration(milliseconds: 40), token: clock.token);
    expect(clock.started, isFalse);
    clock.dispose();
  });

  test('an empty calendar stays closed while a position arrives', () {
    final clock = OmniSpeechClock();
    clock.arm(const [], duration: const Duration(milliseconds: 80));
    clock.onPosition(const Duration(milliseconds: 40), token: clock.token);
    expect(clock.playing, isTrue);
    expect(clock.viseme, isEmpty);
    clock.dispose();
  });

  testWidgets('call states keep the yellow face expressions and the blink', (tester) async {
    Future<void> show(String state) {
      return tester.pumpWidget(MaterialApp(
        home: OmniFaceAvatar(showLabels: false, callState: state),
      ));
    }

    await show('idle');
    expect(find.bySemanticsLabel('Visage OMNI idle sourire_paisible'), findsOneWidget);
    await show('listening');
    expect(find.bySemanticsLabel('Visage OMNI listening regard_attentif'), findsOneWidget);
    await show('thinking');
    expect(find.bySemanticsLabel('Visage OMNI thinking regard_concentre'), findsOneWidget);
    await show('speaking');
    expect(find.bySemanticsLabel('Visage OMNI speaking sourire_naturel'), findsOneWidget);
    await show('interrupted');
    expect(find.bySemanticsLabel('Visage OMNI interrupted sourire_paisible'), findsOneWidget);
    await show('error');
    expect(find.bySemanticsLabel('Visage OMNI error sourire_paisible'), findsOneWidget);
    await show('offline');
    expect(find.bySemanticsLabel('Visage OMNI offline sourire_paisible'), findsOneWidget);

    final clock = OmniSpeechClock();
    clock.arm(cues, duration: const Duration(milliseconds: 160));
    await tester.pumpWidget(MaterialApp(
      home: OmniFaceAvatar(
        showLabels: false,
        callState: 'speaking',
        speechClock: clock,
        speechText: 'bonjour',
      ),
    ));
    clock.onPosition(const Duration(milliseconds: 80), token: clock.token);
    await tester.pump();
    expect(find.bySemanticsLabel('Visage OMNI speaking sourire_naturel'), findsOneWidget);
    clock.interrupt();
    await tester.pumpWidget(MaterialApp(
      home: OmniFaceAvatar(showLabels: false, callState: 'interrupted', speechClock: clock),
    ));
    expect(find.bySemanticsLabel('Visage OMNI interrupted sourire_paisible'), findsOneWidget);
    expect(clock.viseme, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    clock.dispose();
  });
  });
}
