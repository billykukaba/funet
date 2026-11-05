import 'package:flutter_test/flutter_test.dart';
import 'package:funet/omni/action/action.dart';
import 'package:funet/omni/omni.dart';

void main() {
  group('Omni Action Engine — FUNET commands', () {
    late RecordingFunetNavigationBridge bridge;
    late OmniActionEngine engine;

    setUp(() {
      bridge = RecordingFunetNavigationBridge();
      engine = OmniActionEngine(
        funetActions: FunetActions(bridge: bridge),
      );
    });

    test('Omni ouvre Home → OPEN_HOME opens Home page', () async {
      final intent = engine.intentHandler.parse('Omni ouvre Home');
      expect(intent?.code, 'OPEN_HOME');

      final result = await engine.handleUtterance('Omni ouvre Home');
      expect(result, isNotNull);
      expect(result!.success, isTrue);
      expect(result.commandCode, 'OPEN_HOME');
      expect(result.targetPage, 'home');
      expect(bridge.opened, ['home']);
    });

    test('Omni ouvre Chat → OPEN_CHAT opens Chat page', () async {
      final intent = engine.intentHandler.parse('Omni ouvre Chat');
      expect(intent?.code, 'OPEN_CHAT');

      final result = await engine.handleUtterance('Omni ouvre Chat');
      expect(result!.success, isTrue);
      expect(result.commandCode, 'OPEN_CHAT');
      expect(result.targetPage, 'chat');
      expect(bridge.opened, ['chat']);
    });

    test('Omni ouvre Flow → OPEN_FLOW opens Flow page', () async {
      final intent = engine.intentHandler.parse('Omni ouvre Flow');
      expect(intent?.code, 'OPEN_FLOW');

      final result = await engine.handleUtterance('Omni ouvre Flow');
      expect(result!.success, isTrue);
      expect(result.commandCode, 'OPEN_FLOW');
      expect(result.targetPage, 'flow');
      expect(bridge.opened, ['flow']);
    });

    test('Omni ouvre mon profil → OPEN_PROFILE opens Profile/Moi', () async {
      final intent = engine.intentHandler.parse('Omni ouvre mon profil');
      expect(intent?.code, 'OPEN_PROFILE');

      final result = await engine.handleUtterance('Omni ouvre mon profil');
      expect(result!.success, isTrue);
      expect(result.commandCode, 'OPEN_PROFILE');
      expect(result.targetPage, 'profile');
      expect(bridge.opened, ['profile']);
    });

    test(
      'Omni recherche un utilisateur → SEARCH_USER opens user search',
      () async {
        final intent =
            engine.intentHandler.parse('Omni recherche un utilisateur');
        expect(intent?.code, 'SEARCH_USER');

        final result =
            await engine.handleUtterance('Omni recherche un utilisateur');
        expect(result!.success, isTrue);
        expect(result.commandCode, 'SEARCH_USER');
        expect(result.targetPage, 'user_search');
        expect(bridge.opened, ['user_search']);
      },
    );

    test('Montre-moi mon profil maps to OPEN_PROFILE', () {
      expect(
        engine.intentHandler.parseId('Montre-moi mon profil'),
        FunetCommandId.openProfile,
      );
    });

    test('unknown utterance returns null without opening pages', () async {
      final result = await engine.handleUtterance('Omni danse la salsa');
      expect(result, isNull);
      expect(bridge.opened, isEmpty);
    });

    test('command registry exposes the five starter commands', () {
      final codes = engine.registry.all.map((c) => c.code).toSet();
      expect(
        codes,
        {
          'OPEN_HOME',
          'OPEN_CHAT',
          'OPEN_FLOW',
          'OPEN_PROFILE',
          'SEARCH_USER',
        },
      );
    });

    test('Core prepared plan can be executed without changing Core', () async {
      final plan = const OmniActionPlan(
        action: OmniPreparedAction.openChat,
      );
      final result = await engine.executePlan(plan);
      expect(result!.targetPage, 'chat');
      expect(bridge.opened, ['chat']);
    });
  });
}
