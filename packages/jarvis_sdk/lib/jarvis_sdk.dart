/// Autonomous JARVIS SDK — host-agnostic intelligence core.
///
/// Official entry: [JarvisCore.interact].
/// Host apps (FUNET, …) supply [HostNavigationBridge] and brand config.
///
/// Architecture:
/// ```text
/// Host App  →  JarvisCore  →  Unified Intelligence  →  HostNavigationBridge  →  Host App
/// ```
library;

export 'core/jarvis_core.dart';
export 'core/context_manager.dart';
export 'core/response_manager.dart';
export 'engine/action_engine.dart';
export 'engine/reasoning_engine.dart';
export 'action/action.dart';
export 'agents/agents.dart';
export 'intelligence/intelligence.dart';
export 'unified/unified.dart';
export 'identity/identity.dart';
export 'orchestrator/orchestrator.dart';
export 'conversation/conversation.dart';
export 'memory/memory.dart';
export 'context/context.dart';
export 'knowledge/public_knowledge.dart';
export 'knowledge/internal_knowledge.dart';
export 'security/permission_manager.dart';
export 'security/memory_permission.dart';
export 'models/jarvis_models.dart';
export 'voice/voice.dart';
export 'integrations/azure/azure.dart';
export 'host/host.dart';
