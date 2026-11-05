import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/widgets/funet_flow_bubble.dart';
import 'package:funet/features/chat/theme/funet_conversation_theme_store.dart';
import 'package:funet/features/chat/theme/funet_conversation_themes.dart';

void main() {
  group('FunetConversationThemes — 5 thèmes officiels', () {
    test('FUNET Bleu est le défaut, Gris reste disponible', () {
      expect(FunetConversationThemes.defaultTheme.id,
          FunetConversationThemeId.funetBlue);
      expect(FunetConversationThemes.defaultTheme,
          FunetConversationThemes.funetBlue);
      expect(FunetConversationThemes.fromId(FunetConversationThemeId.gray),
          FunetConversationThemes.gray);
    });

    test('exactement 5 thèmes, moteur unique', () {
      expect(FunetConversationThemes.all.length, 5);
      expect(
        FunetConversationThemes.all.map((t) => t.id).toSet(),
        {
          FunetConversationThemeId.gray,
          FunetConversationThemeId.funetBlue,
          FunetConversationThemeId.rose,
          FunetConversationThemeId.black,
          FunetConversationThemeId.white,
        },
      );
    });

    test('Gris — fond sombre + bulles bleues sortantes', () {
      final t = FunetConversationThemes.gray;
      expect(t.background, const Color(0xFF30343A));
      expect(t.outgoingBubbleColor, const Color(0xFF168DFF));
      expect(t.isLight, isFalse);
      expect(t.patternOpacity, lessThan(0.2));
    });

    test('FUNET Bleu — signature', () {
      final t = FunetConversationThemes.funetBlue;
      expect(t.primaryColor, const Color(0xFF19A9FF));
      expect(t.background, const Color(0xFF031426));
      expect(t.isLight, isFalse);
    });

    test('Rose — accents roses', () {
      final t = FunetConversationThemes.rose;
      expect(t.outgoingBubbleColor, const Color(0xFFFF72AD));
      expect(t.primaryColor, const Color(0xFFFF78B6));
      expect(t.isLight, isFalse);
    });

    test('Noir — profond', () {
      final t = FunetConversationThemes.black;
      expect(t.background, const Color(0xFF050607));
      expect(t.outgoingBubbleColor, const Color(0xFF168DFF));
      expect(t.isLight, isFalse);
    });

    test('Blanc — lumineux + contraste', () {
      final t = FunetConversationThemes.white;
      expect(t.isLight, isTrue);
      expect(t.background.computeLuminance(), greaterThan(0.5));
      expect(t.textColor.computeLuminance(), lessThan(0.3));
      expect(t.incomingBubbleColor, const Color(0xFFE0E7EE));
    });
  });

  group('Persistance conversationId → themeId', () {
    late FunetConversationThemeStore store;

    setUp(() {
      store = FunetConversationThemeStore.instance;
    });

    test('défaut FUNET Bleu sans préférence', () {
      expect(
          store.idFor('conv-new-default'), FunetConversationThemeId.funetBlue);
      expect(store.themeFor('conv-new-default').id,
          FunetConversationThemeId.funetBlue);
    });

    test('thèmes indépendants par conversation', () {
      store.setTheme('lea', FunetConversationThemeId.rose);
      store.setTheme('thomas', FunetConversationThemeId.gray);
      store.setTheme('sarah', FunetConversationThemeId.black);

      expect(store.idFor('lea'), FunetConversationThemeId.rose);
      expect(store.idFor('thomas'), FunetConversationThemeId.gray);
      expect(store.idFor('sarah'), FunetConversationThemeId.black);
    });

    test('changements de thème en chaîne', () {
      const id = 'chain-conv';
      store.setTheme(id, FunetConversationThemeId.gray);
      store.setTheme(id, FunetConversationThemeId.funetBlue);
      store.setTheme(id, FunetConversationThemeId.rose);
      store.setTheme(id, FunetConversationThemeId.black);
      store.setTheme(id, FunetConversationThemeId.white);
      expect(store.idFor(id), FunetConversationThemeId.white);
      store.setTheme(id, FunetConversationThemeId.gray);
      expect(store.idFor(id), FunetConversationThemeId.gray);
    });

    test('hydrate depuis sharedThemeId space store', () {
      const id = 'hydrate-conv';
      store.setTheme(id, FunetConversationThemeId.funetBlue);
      // Simule oubli mémoire locale puis hydrate.
      store.hydrateFromSpaceStore(id);
      expect(store.idFor(id), FunetConversationThemeId.funetBlue);
    });
  });

  group('UI thème — background + selector + bulles', () {
    testWidgets('background + motifs pour chaque thème', (tester) async {
      for (final theme in FunetConversationThemes.all) {
        await tester.pumpWidget(
          MaterialApp(
            home: FunetConversationBackground(
              theme: theme,
              child: const Center(child: Text('ok')),
            ),
          ),
        );
        expect(find.byType(FunetConversationBackground), findsOneWidget);
        expect(find.byType(CustomPaint), findsWidgets);
        expect(find.text('ok'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('selector affiche les 5 thèmes + sélection', (tester) async {
      FunetConversationThemeId? picked;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FunetConversationThemeSelector(
              selectedTheme: FunetConversationThemeId.gray,
              onThemeSelected: (id) => picked = id,
            ),
          ),
        ),
      );
      expect(find.text('Gris'), findsOneWidget);
      expect(find.text('FUNET Bleu'), findsOneWidget);
      expect(find.text('Rose'), findsOneWidget);
      expect(find.text('Noir'), findsOneWidget);
      expect(find.text('Blanc'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);

      await tester.tap(find.text('Rose'));
      expect(picked, FunetConversationThemeId.rose);
    });

    testWidgets('palette bulles utilise tokens thème — géométrie inchangée',
        (tester) async {
      for (final theme in FunetConversationThemes.all) {
        final mine = FunetFlowBubble.paletteFor(
          mine: true,
          luminance: 0.1,
          conversationTheme: theme,
        );
        final theirs = FunetFlowBubble.paletteFor(
          mine: false,
          luminance: 0.1,
          conversationTheme: theme,
        );
        expect(mine.fill, theme.outgoingBubbleColor);
        expect(theirs.fill, theme.incomingBubbleColor);
      }

      // Sans thème conversation : palette historique (pas de régression).
      final legacy = FunetFlowBubble.paletteFor(mine: true, luminance: 0.2);
      expect(legacy.fill, const Color(0xFF007AFF));
    });

    testWidgets('ActiveConversationTheme injecte les tokens', (tester) async {
      late FunetConversationTheme seen;
      await tester.pumpWidget(
        MaterialApp(
          home: FunetActiveConversationTheme(
            theme: FunetConversationThemes.rose,
            child: Builder(
              builder: (context) {
                seen = FunetActiveConversationTheme.of(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(seen.id, FunetConversationThemeId.rose);
    });

    testWidgets('responsive petit / grand écran', (tester) async {
      for (final size in [const Size(320, 640), const Size(1400, 900)]) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpWidget(
          MaterialApp(
            home: FunetConversationBackground(
              theme: FunetConversationThemes.gray,
              child: FunetConversationThemeSelector(
                selectedTheme: FunetConversationThemeId.gray,
                onThemeSelected: (_) {},
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
      addTearDown(() => tester.binding.setSurfaceSize(null));
    });
  });
}
