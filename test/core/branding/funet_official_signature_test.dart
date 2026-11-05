import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/branding/funet_official_signature.dart';
import 'package:funet/core/theme/funet_colors.dart';

void main() {
  Widget host(Widget child, {Size size = const Size(390, 200)}) {
    return MediaQuery(
      data: MediaQueryData(size: size),
      child: MaterialApp(
        theme: FunetTheme.theme,
        home: Scaffold(
          backgroundColor: FunetColors.background,
          body: Center(child: child),
        ),
      ),
    );
  }

  FunetWordmarkDrawPainter? wordPainter(WidgetTester tester) {
    final paints = tester.widgetList<CustomPaint>(find.byType(CustomPaint));
    for (final w in paints) {
      if (w.painter is FunetWordmarkDrawPainter) {
        return w.painter! as FunetWordmarkDrawPainter;
      }
    }
    return null;
  }

  FunetWifiMarkPainter? wifiPainter(WidgetTester tester) {
    final paints = tester.widgetList<CustomPaint>(find.byType(CustomPaint));
    for (final w in paints) {
      if (w.painter is FunetWifiMarkPainter) {
        return w.painter! as FunetWifiMarkPainter;
      }
    }
    return null;
  }

  testWidgets('statique — mot-symbole + Wi-Fi à l’état final', (tester) async {
    await tester.pumpWidget(
      host(const FunetOfficialSignature(height: 40, animate: false)),
    );
    await tester.pump();

    expect(find.byType(FunetOfficialSignature), findsOneWidget);
    final word = wordPainter(tester);
    final wifi = wifiPainter(tester);
    expect(word, isNotNull);
    expect(wifi, isNotNull);
    expect(word!.progress, closeTo(1, 0.01));
    expect(wifi!.progress, closeTo(1, 0.01));
    expect(wifi.color, FunetOfficialSignatureTokens.wifiColor);
    expect(word.blue, FunetOfficialSignatureTokens.wordmarkColor);
    expect(tester.takeException(), isNull);
  });

  testWidgets('taille — height scale le glyph et le Wi-Fi', (tester) async {
    await tester.pumpWidget(
      host(const FunetOfficialSignature(height: 28, animate: false)),
    );
    await tester.pump();
    final small = tester.getSize(find.byType(FunetOfficialSignature));

    await tester.pumpWidget(
      host(const FunetOfficialSignature(height: 56, animate: false)),
    );
    await tester.pump();
    final large = tester.getSize(find.byType(FunetOfficialSignature));

    expect(large.width, greaterThan(small.width));
    expect(large.height, greaterThan(small.height));
    expect(small.height, lessThanOrEqualTo(40));
    expect(large.height, lessThanOrEqualTo(70));
  });

  testWidgets('Wi-Fi proche — gap proportionnel et serré', (tester) async {
    const h = 48.0;
    await tester.pumpWidget(
      host(const FunetOfficialSignature(height: h, animate: false)),
    );
    await tester.pump();

    final total = tester.getSize(find.byType(FunetOfficialSignature));
    final expectedWordW = FunetWordmarkGeometry.intrinsicWidthFor(h);
    const wifiW = h * 0.90 * 0.76;
    final gap = (h * 0.055).clamp(1.5, 8.0);
    // Largeur totale ≈ mot + gap + wifi (tolérance layout).
    expect(total.width, closeTo(expectedWordW + gap + wifiW, 2.0));
    expect(gap, lessThan(h * 0.12));
  });

  test('géométrie N — fill borné et stem cohérent', () {
    expect(FunetWordmarkGeometry.stemRatio, lessThan(0.24));
    expect(FunetWordmarkGeometry.stemRatio, greaterThan(0.16));
    // À progression finale, le peintre expose fill complet (progress=1).
    const painter = FunetWordmarkDrawPainter(
      progress: 1,
      spark: 1,
      finish: 1,
      glowOn: false,
      glowFactor: 1,
      showTip: false,
      blue: Color(0xFF19A9FF),
      cyan: Color(0xFF42E8F5),
      accent: Color(0xFF19A9FF),
    );
    expect(painter.progress, 1);
    expect(painter.glowOn, isFalse);
  });

  testWidgets('petite taille — pas d’exception ni overflow', (tester) async {
    await tester.pumpWidget(
      host(const FunetOfficialSignature(height: 14, animate: false)),
    );
    await tester.pump();
    expect(find.byType(FunetOfficialSignature), findsOneWidget);
    expect(tester.takeException(), isNull);
    final size = tester.getSize(find.byType(FunetOfficialSignature));
    expect(size.width, greaterThan(0));
    expect(size.height, greaterThan(0));
  });

  testWidgets('semanticLabel exposé', (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        host(
          const FunetOfficialSignature(
            height: 36,
            animate: false,
            semanticLabel: 'Signature FUNET officielle',
          ),
        ),
      );
      await tester.pump();

      expect(
        tester.getSemantics(find.byType(FunetOfficialSignature)),
        matchesSemantics(
          label: 'Signature FUNET officielle',
          isImage: true,
        ),
      );
    } finally {
      handle.dispose();
    }
  });

  testWidgets('animation — progression lettres puis Wi-Fi puis stabilisation',
      (tester) async {
    final key = GlobalKey<FunetOfficialSignatureState>();
    await tester.pumpWidget(
      host(
        FunetOfficialSignature(
          key: key,
          height: 36,
          animate: true,
        ),
      ),
    );
    await tester.pump();

    expect(key.currentState, isNotNull);

    // Début : lettres peu avancées, Wi-Fi encore à 0.
    await tester.pump(const Duration(milliseconds: 180));
    var word = wordPainter(tester)!;
    var wifi = wifiPainter(tester)!;
    expect(word.progress, lessThan(0.55));
    expect(wifi.progress, lessThan(0.15));

    // Milieu : lettres largement dessinées.
    await tester.pump(const Duration(milliseconds: 700));
    word = wordPainter(tester)!;
    wifi = wifiPainter(tester)!;
    expect(word.progress, greaterThan(0.45));

    // Fin : état stable.
    await tester.pumpAndSettle();
    word = wordPainter(tester)!;
    wifi = wifiPainter(tester)!;
    expect(word.progress, closeTo(1, 0.01));
    expect(wifi.progress, closeTo(1, 0.01));
    expect(tester.takeException(), isNull);

    // Relance explicite.
    key.currentState!.play();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    word = wordPainter(tester)!;
    expect(word.progress, lessThan(0.4));
    await tester.pumpAndSettle();
    expect(wordPainter(tester)!.progress, closeTo(1, 0.01));
  });

  testWidgets('animate false — play() reste à l’état final', (tester) async {
    final key = GlobalKey<FunetOfficialSignatureState>();
    await tester.pumpWidget(
      host(
        FunetOfficialSignature(
          key: key,
          height: 36,
          animate: false,
        ),
      ),
    );
    await tester.pump();

    key.currentState!.play();
    await tester.pump();

    expect(key.currentState!.controller.value, closeTo(1, 0.01));
    expect(wordPainter(tester)!.progress, closeTo(1, 0.01));
    expect(wifiPainter(tester)!.progress, closeTo(1, 0.01));
  });

  testWidgets('reduce animations → rendu final immédiat', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 200),
          disableAnimations: true,
        ),
        child: MaterialApp(
          theme: FunetTheme.theme,
          home: const Scaffold(
            body: Center(
              child: FunetOfficialSignature(height: 36, animate: true),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    expect(wordPainter(tester)!.progress, closeTo(1, 0.01));
    expect(wifiPainter(tester)!.progress, closeTo(1, 0.01));
  });

  testWidgets('rebuild avec animate inchangé ne relance pas en boucle',
      (tester) async {
    final key = GlobalKey<FunetOfficialSignatureState>();
    await tester.pumpWidget(
      host(
        FunetOfficialSignature(
          key: key,
          height: 36,
          animate: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      host(
        FunetOfficialSignature(
          key: key,
          height: 36,
          animate: true,
          showGlow: true,
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(wordPainter(tester)!.progress, closeTo(1, 0.01));
  });

  test('letterProgress — ordre F→U→N→E→T avec chevauchement', () {
    expect(FunetWordmarkGeometry.letterProgress(0.0, 0), 0);
    expect(FunetWordmarkGeometry.letterProgress(0.20, 0), greaterThan(0.5));
    expect(FunetWordmarkGeometry.letterProgress(0.20, 1), lessThan(0.5));
    expect(FunetWordmarkGeometry.letterProgress(1.0, 4), 1);
  });

  test('wifi painter shouldRepaint si progress / couleur change', () {
    const a = FunetWifiMarkPainter(color: Colors.white, progress: 0.2);
    const b = FunetWifiMarkPainter(color: Colors.white, progress: 0.8);
    const c = FunetWifiMarkPainter(color: Colors.blue, progress: 0.2);
    expect(a.shouldRepaint(b), isTrue);
    expect(a.shouldRepaint(c), isTrue);
    expect(a.shouldRepaint(a), isFalse);
  });

  test('word painter shouldRepaint si progress change', () {
    const a = FunetWordmarkDrawPainter(
      progress: 0.2,
      spark: 1,
      finish: 0,
      glowOn: true,
      glowFactor: 1,
      showTip: true,
      blue: Colors.blue,
      cyan: Colors.cyan,
      accent: Colors.blue,
    );
    const b = FunetWordmarkDrawPainter(
      progress: 0.8,
      spark: 1,
      finish: 0,
      glowOn: true,
      glowFactor: 1,
      showTip: true,
      blue: Colors.blue,
      cyan: Colors.cyan,
      accent: Colors.blue,
    );
    expect(a.shouldRepaint(b), isTrue);
    expect(a.shouldRepaint(a), isFalse);
  });

  test('shine painter shouldRepaint si progress change', () {
    const a = FunetSignatureShinePainter(
      progress: 0.2,
      intensity: 0.5,
      blue: Colors.blue,
      cyan: Colors.cyan,
    );
    const b = FunetSignatureShinePainter(
      progress: 0.8,
      intensity: 0.5,
      blue: Colors.blue,
      cyan: Colors.cyan,
    );
    expect(a.shouldRepaint(b), isTrue);
    expect(a.shouldRepaint(a), isFalse);
  });

  test('tokens officiels alignés sur FunetColors + cyan', () {
    expect(FunetOfficialSignatureTokens.wordmark, 'FUNET');
    expect(FunetOfficialSignatureTokens.wordmarkColor, FunetColors.primary);
    expect(FunetOfficialSignatureTokens.wifiColor, FunetColors.white);
    expect(FunetOfficialSignatureTokens.cyanGlow, const Color(0xFF42E8F5));
  });

  testWidgets('glow désactivable', (tester) async {
    await tester.pumpWidget(
      host(
        const FunetOfficialSignature(
          height: 36,
          animate: false,
          showGlow: false,
        ),
      ),
    );
    await tester.pump();
    expect(wordPainter(tester)!.glowOn, isFalse);
    expect(wifiPainter(tester)!.glowOn, isFalse);
  });

  testWidgets('contrôleur libéré sans fuite après dispose', (tester) async {
    final key = GlobalKey<FunetOfficialSignatureState>();
    await tester.pumpWidget(
      host(
        FunetOfficialSignature(
          key: key,
          height: 36,
          animate: true,
        ),
      ),
    );
    await tester.pump();
    final c = key.currentState!.controller;
    expect(c.isAnimating || c.value < 1 || c.value == 0, isTrue);

    await tester.pumpWidget(host(const SizedBox.shrink()));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
