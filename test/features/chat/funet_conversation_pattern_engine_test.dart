import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/features/chat/theme/funet_conversation_pattern_engine.dart';
import 'package:funet/features/chat/theme/funet_conversation_theme_store.dart';
import 'package:funet/features/chat/theme/funet_conversation_themes.dart';

void main() {
  test('cinq configurations officielles, FUNET Bleu par défaut', () {
    expect(
      FunetConversationBackground.patternConfigFor(
        FunetConversationThemes.defaultTheme,
      ),
      same(FunetConversationPatternThemes.funetBlue),
    );
    expect(
      FunetConversationBackground.patternConfigFor(FunetConversationThemes.funetBlue).seed,
      74291,
    );
    expect(
      FunetConversationBackground.patternConfigFor(FunetConversationThemes.rose).accentColor,
      const Color(0xFFFF5C9A),
    );
    expect(
      FunetConversationBackground.patternConfigFor(FunetConversationThemes.black).seed,
      52918,
    );
    expect(
      FunetConversationBackground.patternConfigFor(FunetConversationThemes.gray).seed,
      31672,
    );
    expect(
      FunetConversationBackground.patternConfigFor(FunetConversationThemes.white).maximumOpacity,
      0.055,
    );
    expect(FunetPatternLibrary.all.length, greaterThanOrEqualTo(38));
    expect(
      FunetPatternLibrary.all.map((item) => item.category).toSet(),
      FunetPatternCategory.values.toSet(),
    );
  });

  testWidgets('chaque thème peint le moteur, pas une grille de widgets', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final seeds = <int>[];
    for (final theme in FunetConversationThemes.all) {
      await tester.pumpWidget(
        MaterialApp(
          home: FunetConversationBackground(
            theme: theme,
            child: const Center(child: Text('message')),
          ),
        ),
      );
      final background = tester.widget<FunetConversationPatternBackground>(
        find.byType(FunetConversationPatternBackground),
      );
      seeds.add(background.config.seed);
      expect(
        _painters(tester).where((painter) => painter.config.seed == background.config.seed),
        hasLength(1),
      );
      expect(find.text('message'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final bytes = await tester.runAsync(
        () => _paintPng(background.config, const Size(390, 700)),
      );
      expect(bytes, isNotNull);
      expect(bytes!.length, greaterThan(500));
    }
    expect(seeds.toSet().length, 5);
  });

  testWidgets('le fond change avec le thème et reste propre à la conversation', (tester) async {
    final store = FunetConversationThemeStore.instance;
    const left = 'pattern-left';
    const right = 'pattern-right';
    store.setTheme(left, FunetConversationThemeId.funetBlue);
    store.setTheme(right, FunetConversationThemeId.rose);

    Future<void> pumpBoth() async {
      await tester.pumpWidget(
        MaterialApp(
          home: Row(
            children: [
              Expanded(
                child: FunetConversationBackground(
                  theme: store.themeFor(left),
                  child: const Text('gauche'),
                ),
              ),
              Expanded(
                child: FunetConversationBackground(
                  theme: store.themeFor(right),
                  child: const Text('droite'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    await pumpBoth();
    var painters = _painters(tester);
    expect(painters[0].config.seed, FunetConversationPatternThemes.funetBlue.seed);
    expect(painters[1].config.seed, FunetConversationPatternThemes.rose.seed);

    const order = [
      FunetConversationThemeId.rose,
      FunetConversationThemeId.black,
      FunetConversationThemeId.gray,
      FunetConversationThemeId.white,
      FunetConversationThemeId.funetBlue,
    ];
    for (final id in order) {
      store.setTheme(left, id);
      await pumpBoth();
      painters = _painters(tester);
      expect(
        painters[0].config.seed,
        FunetConversationBackground.patternConfigFor(FunetConversationThemes.fromId(id)).seed,
      );
      expect(painters[1].config.seed, FunetConversationPatternThemes.rose.seed);
    }
  });

  testWidgets('scroll et tap traversent le fond', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: FunetConversationBackground(
          theme: FunetConversationThemes.funetBlue,
          child: ListView(
            children: [
              for (var i = 0; i < 40; i++)
                SizedBox(height: 48, child: Text('ligne $i')),
              TextButton(
                onPressed: () => tapped = true,
                child: const Text('ouvrir'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.scrollUntilVisible(find.text('ouvrir'), 200);
    await tester.tap(find.text('ouvrir'));
    await tester.pump();
    expect(tapped, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('même seed, même image', (tester) async {
    const size = Size(390, 700);
    final first = await tester.runAsync(
      () => _paintPng(FunetConversationPatternThemes.funetBlue, size),
    );
    final second = await tester.runAsync(
      () => _paintPng(FunetConversationPatternThemes.funetBlue, size),
    );
    final rose = await tester.runAsync(
      () => _paintPng(FunetConversationPatternThemes.rose, size),
    );
    expect(first, second);
    expect(first, isNot(rose));
    final painter = FunetConversationPatternPainter(
      config: FunetConversationPatternThemes.funetBlue,
    );
    expect(
      painter.shouldRepaint(
        FunetConversationPatternPainter(config: FunetConversationPatternThemes.funetBlue),
      ),
      isFalse,
    );
    expect(
      painter.shouldRepaint(
        FunetConversationPatternPainter(config: FunetConversationPatternThemes.white),
      ),
      isTrue,
    );
  });
}

Future<List<int>> _paintPng(FunetConversationPatternConfig config, Size size) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF031426));
  FunetConversationPatternPainter(config: config).paint(canvas, size);
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.round(), size.height.round());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

List<FunetConversationPatternPainter> _painters(WidgetTester tester) {
  return tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((paint) => paint.painter)
      .whereType<FunetConversationPatternPainter>()
      .toList();
}
