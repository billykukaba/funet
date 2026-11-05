import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:funet/app/theme/funet_theme.dart';
import 'package:funet/core/call/funet_call_layout.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/user/funet_current_user_store.dart';
import 'package:funet/features/fusion/domain/fusion_session_controller.dart';
import 'package:funet/features/fusion/presentation/fusion_call_page.dart';
import 'package:funet/features/fusion/presentation/fusion_setup_page.dart';

String get _local => FunetCurrentUserStore.instance.user.displayName;

List<String> _names(int n) =>
    List.generate(n, (i) => i == 0 ? _local : 'Guest$i');

Future<void> _pumpCall(
  WidgetTester tester, {
  required FusionMode mode,
  required List<String> participants,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: FunetTheme.theme,
      home: FusionCallPage(
        mode: mode,
        participants: participants,
        title: 'Test Fusion',
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 950));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Fusion disposition — vidéo mobile', () {
    testWidgets('1 participant — scène sans grille secondaire', (tester) async {
      await _pumpCall(
        tester,
        mode: FusionMode.video,
        participants: _names(1),
      );
      expect(find.textContaining(_local), findsWidgets);
      expect(find.byType(GridView), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('2 participants — pip / rail', (tester) async {
      await _pumpCall(
        tester,
        mode: FusionMode.video,
        participants: _names(2),
      );
      expect(find.textContaining('Guest1'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('4 participants — grille secondaire réelle', (tester) async {
      await _pumpCall(
        tester,
        mode: FusionMode.video,
        participants: _names(4),
      );
      expect(find.byType(GridView), findsOneWidget);
      final grid = tester.widget<GridView>(find.byType(GridView));
      expect(grid.childrenDelegate.estimatedChildCount, 3);
      expect(tester.takeException(), isNull);
    });

    testWidgets('7 participants — max UI, pas d’overflow', (tester) async {
      await _pumpCall(
        tester,
        mode: FusionMode.video,
        participants: _names(7),
      );
      expect(find.byType(GridView), findsOneWidget);
      final grid = tester.widget<GridView>(find.byType(GridView));
      expect(grid.childrenDelegate.estimatedChildCount, 6);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dépassement limite — UI plafonne à 7', (tester) async {
      await _pumpCall(
        tester,
        mode: FusionMode.video,
        participants: _names(10),
      );
      final grids = find.byType(GridView);
      expect(grids, findsOneWidget);
      final grid = tester.widget<GridView>(grids);
      expect(grid.childrenDelegate.estimatedChildCount, lessThanOrEqualTo(6));
      expect(
        FunetCallParticipantLimits.resolve(isVideo: true, width: 390),
        7,
      );
    });
  });

  group('Fusion disposition — audio', () {
    testWidgets('1 / 7 / 15 — grille audio', (tester) async {
      for (final n in [1, 7, 15]) {
        await _pumpCall(
          tester,
          mode: FusionMode.vocal,
          participants: _names(n),
        );
        expect(find.byType(GridView), findsOneWidget);
        final grid = tester.widget<GridView>(find.byType(GridView));
        expect(grid.childrenDelegate.estimatedChildCount, n);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      }
    });
  });

  group('Fusion disposition — PC vidéo', () {
    testWidgets('layout latéral adaptatif @ 1100', (tester) async {
      await _pumpCall(
        tester,
        mode: FusionMode.video,
        participants: _names(8),
        size: const Size(1100, 800),
      );
      expect(find.byType(ListView), findsWidgets);
      expect(find.byType(GridView), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('Fusion disposition — locuteur / caméra / arrivée', () {
    testWidgets('changement de locuteur simulé — pas de crash', (tester) async {
      await _pumpCall(
        tester,
        mode: FusionMode.video,
        participants: _names(4),
      );
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('noms visibles (caméra off = avatar + label)', (tester) async {
      await _pumpCall(
        tester,
        mode: FusionMode.video,
        participants: _names(3),
      );
      expect(find.textContaining(_local), findsWidgets);
      expect(find.textContaining('Guest1'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    test('arrivée / départ — callbacks session', () {
      final session = FusionSessionController(
        localDisplayName: _local,
        seedParticipantNames: _names(3),
      );
      expect(session.allParticipants.length, 3);
      session.addParticipants(['NewGuest']);
      expect(session.allParticipants.length, 4);
      session.removeFromFusion('Guest1');
      expect(session.participantByName('Guest1'), isNull);
      expect(session.allParticipants.length, 3);
      session.dispose();
    });

    testWidgets('petits et grands écrans — pas d’exception', (tester) async {
      for (final size in [
        const Size(320, 640),
        const Size(390, 844),
        const Size(428, 926),
        const Size(1100, 800),
      ]) {
        await _pumpCall(
          tester,
          mode: FusionMode.video,
          participants: _names(5),
          size: size,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      }
    });

    test('tokens bordure locuteur', () {
      expect(FunetColorRoles.fusionActiveSpeaker, isNotNull);
      expect(FunetColorRoles.fusionIdleBorder.a, lessThan(0.3));
    });

    testWidgets('contrôles appel — header / mode présents', (tester) async {
      await _pumpCall(
        tester,
        mode: FusionMode.video,
        participants: _names(2),
      );
      expect(find.text('Test Fusion'), findsOneWidget);
      expect(find.text('Audio'), findsOneWidget);
      expect(find.text('Vidéo'), findsOneWidget);
    });
  });

  group('Limites invitation', () {
    test('cap vidéo mobile vs audio', () {
      expect(
        FunetCallParticipantLimits.resolve(isVideo: true, width: 390),
        FunetCallParticipantLimits.mobileVideoTotal,
      );
      expect(
        FunetCallParticipantLimits.resolve(isVideo: false, width: 390),
        FunetCallParticipantLimits.audioTotal,
      );
    });

    test('modèle sans hard cap — cap UI à l’invitation', () {
      final session = FusionSessionController(
        localDisplayName: _local,
        seedParticipantNames: _names(7),
      );
      expect(session.addParticipants(['Extra8']), isTrue);
      expect(session.allParticipants.length, 8);
      session.dispose();
    });
  });
}
