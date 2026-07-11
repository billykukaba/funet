import 'package:funet/core/jarvis/context_engine.dart';

/// @deprecated Use [ContextEngine.instance.getRealtimeState].
abstract final class FunetAwarenessSnapshot {
  static Map<String, dynamic> build({
    String currentScreen = 'home',
    int currentTabIndex = 0,
  }) {
    ContextEngine.instance.updateContext(
      currentScreen: currentScreen,
      currentTabIndex: currentTabIndex,
    );
    return ContextEngine.instance.getRealtimeState();
  }

  static String screenForTab(int index) => ContextEngine.screenForTab(index);
}
