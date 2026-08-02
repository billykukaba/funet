// Smoke test — écran d’auth FUNET.
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/app.dart';
import 'package:funet/app/funet_startup_binder.dart';

void main() {
  setUp(() {
    FunetStartupBinder.disableBackgroundInit = true;
  });

  tearDown(() {
    FunetStartupBinder.disableBackgroundInit = false;
  });

  testWidgets('FUNET auth screen smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const FunetApp());
    await tester.pump();

    // Splash : prêt + sortie anticipée (~5 s) + fondu.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('FUNET'), findsWidgets);
    expect(find.text('Welcome to FUNET'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.text('Créer un compte'), findsOneWidget);
  });
}
