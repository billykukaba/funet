import 'package:flutter/widgets.dart';
import 'package:funet/core/data/mock_data.dart';
import 'package:funet/core/jarvis/context_engine.dart';
import 'package:funet/core/jarvis/integration/funet_host_navigation_bridge.dart';
import 'package:funet/core/jarvis/jarvis_models.dart';
import 'package:funet/core/navigation/funet_back_navigation.dart';
import 'package:jarvis_sdk/jarvis_sdk.dart';

/// Product singleton — unique FUNET entry into autonomous [JarvisCore].
///
/// Bridges product [ContextEngine] → foundation ContextManager, and
/// [HostNavigationBridge] → [FunetHostNavigationBridge].
class FunetJarvisRuntime {
  FunetJarvisRuntime._();

  static final FunetJarvisRuntime instance = FunetJarvisRuntime._();

  final FunetHostNavigationBridge _bridge = FunetHostNavigationBridge();
  JarvisCore? _core;
  bool _initialized = false;

  JarvisCore get core {
    _ensureCore();
    return _core!;
  }

  bool get isInitialized => _initialized;

  void _ensureCore() {
    if (_core != null) return;
    _core = JarvisCore(
      navigationBridge: _bridge,
      identity: const JarvisIdentity(brand: HostBrand.funet),
    );
    _initialized = true;
  }

  /// Attach UI context for Action Gateway navigation / search.
  void attachContext(BuildContext context) {
    _ensureCore();
    _bridge.attachContext(context);
  }

  /// Sync product runtime context into the foundation Context Engine.
  void syncFromProductContext({BuildContext? context}) {
    _ensureCore();
    if (context != null) {
      _bridge.attachContext(context);
      final tab = FunetRootScope.maybeOf(context)?.currentIndex ?? 0;
      ContextEngine.instance.updateContext(
        currentTabIndex: tab,
        currentScreen: ContextEngine.screenForTab(tab),
      );
    }

    final snap = ContextEngine.instance.getRealtimeState();
    final extras = <String, String>{
      for (final e in snap.entries)
        if (e.value != null) e.key: '${e.value}',
    };
    core.contextManager.merge(
      userId: MockData.currentUser.id,
      screenId: snap['current_screen'] as String? ?? 'home',
      locale: snap['user_language'] as String? ?? 'fr_FR',
      extras: extras,
    );
  }

  /// Local Unified Intelligence turn. Returns null when cloud Core should run.
  Future<JarvisInteractionResult?> tryLocalInteract(
    String text, {
    BuildContext? context,
    bool dispatchPreparedAction = true,
  }) async {
    syncFromProductContext(context: context);
    final result = await core.interact(
      text,
      dispatchPreparedAction: dispatchPreparedAction,
      preferLocalCapabilities: true,
    );
    if (result.escalateToCloud) return null;
    return result;
  }

  /// Map a Core turn to the product [JarvisCommandResponse] contract.
  JarvisCommandResponse toCommandResponse(JarvisInteractionResult result) {
    final action = result.actionResult;
    if (action != null && action.success) {
      return JarvisCommandResponse(
        success: true,
        action: _actionCode(result),
        message: result.message,
        payload: {
          'source': 'jarvis_core',
          'targetPage': action.targetPage,
          'capabilities':
              result.capabilitiesUsed.map((c) => c.name).toList(),
        },
        requiresConfirmation: result.requiresConfirmation,
      );
    }

    if (result.requiresConfirmation) {
      return JarvisCommandResponse(
        success: true,
        action: JarvisActions.conversation,
        message: result.message,
        payload: {
          'source': 'jarvis_core',
          'capabilities':
              result.capabilitiesUsed.map((c) => c.name).toList(),
        },
        requiresConfirmation: true,
      );
    }

    final plan = result.actionPlan.action;
    if (plan != JarvisPreparedAction.none && result.actionResult == null) {
      return JarvisCommandResponse(
        success: true,
        action: _preparedToProductAction(plan),
        message: result.message,
        payload: {
          'source': 'jarvis_core',
          'prepared': true,
          'capabilities':
              result.capabilitiesUsed.map((c) => c.name).toList(),
        },
      );
    }

    return JarvisCommandResponse(
      success: true,
      action: JarvisActions.conversation,
      message: result.message,
      payload: {
        'source': 'jarvis_core',
        'capabilities': result.capabilitiesUsed.map((c) => c.name).toList(),
        if (result.unified != null)
          'domain': result.unified!.intelligence.intention.domain.name,
      },
      requiresConfirmation: result.requiresConfirmation,
    );
  }

  String _actionCode(JarvisInteractionResult result) {
    final page = result.actionResult?.targetPage;
    return switch (page) {
      'home' => JarvisActions.openHome,
      'chat' => JarvisActions.openChat,
      'flow' => JarvisActions.openFlow,
      'profile' => JarvisActions.openMe,
      _ => _preparedToProductAction(result.actionPlan.action),
    };
  }

  String _preparedToProductAction(JarvisPreparedAction action) {
    return switch (action) {
      JarvisPreparedAction.openHome => JarvisActions.openHome,
      JarvisPreparedAction.openChat => JarvisActions.openChat,
      JarvisPreparedAction.openFlow => JarvisActions.openFlow,
      JarvisPreparedAction.openProfile => JarvisActions.openMe,
      JarvisPreparedAction.searchUser => JarvisActions.searchUser,
      JarvisPreparedAction.none => JarvisActions.conversation,
    };
  }

  /// Telemetry-friendly capability names (never show to users as separate AIs).
  List<JarvisCapability> lastCapabilities(JarvisInteractionResult result) =>
      result.capabilitiesUsed;
}
