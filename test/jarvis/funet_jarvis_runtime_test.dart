import 'package:flutter_test/flutter_test.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/jarvis/funet_jarvis_runtime.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:jarvis_sdk/models/jarvis_models.dart';

void main() {
  group('FunetJarvisRuntime — product → Jarvis Core', () {
    late FunetJarvisRuntime runtime;

    setUp(() {
      runtime = FunetJarvisRuntime.instance;
      ContextEngine.instance.updateContext(
        currentScreen: 'home',
        currentTabIndex: 0,
      );
      runtime.syncFromProductContext();
    });

    test('initialization exposes a single JarvisCore', () {
      expect(runtime.core, isNotNull);
      expect(identical(runtime.core, FunetJarvisRuntime.instance.core), isTrue);
    });

    test('sync copies product ContextEngine into ContextManager', () {
      ContextEngine.instance.updateContext(
        currentScreen: 'chat',
        currentTabIndex: 3,
      );
      runtime.syncFromProductContext();
      expect(runtime.core.contextManager.current.screenId, 'chat');
      expect(
          runtime.core.contextManager.current.extras['current_screen'], 'chat');
    });

    test('Bonjour Jarvis handled locally via Core', () async {
      final local = await runtime.tryLocalInteract('Bonjour Jarvis.');
      expect(local, isNotNull);
      expect(local!.escalateToCloud, isFalse);
      expect(local.message, runtime.core.identity.greeting());
      final mapped = runtime.toCommandResponse(local);
      expect(mapped.action, JarvisActions.conversation);
      expect(mapped.success, isTrue);
    });

    test('open Home prepares Action Gateway path', () async {
      final local = await runtime.tryLocalInteract(
        'Prépare une action pour ouvrir Home.',
        dispatchPreparedAction: false,
      );
      expect(local, isNotNull);
      expect(local!.actionPlan.action, JarvisPreparedAction.openHome);
      final mapped = runtime.toCommandResponse(local);
      expect(mapped.action, JarvisActions.openHome);
    });

    test('general chatter escalates to cloud Core', () async {
      final local = await runtime.tryLocalInteract(
        'Raconte-moi une blague sur les chats',
      );
      expect(local, isNull);
    });
  });
}
