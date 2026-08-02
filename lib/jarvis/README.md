# Jarvis Core (FUNET)

Foundation package under `lib/jarvis/`.

Identité / fonctionnement : **Tome 5** — `docs/jarvis/Tome_5_Bible_Fonctionnement_JARVIS.md` (**INTERNE**).  
Architecture fonctionnelle (12 piliers, **validé**) : **Tome 6** — `docs/jarvis/bible/TOME_6_ARCHITECTURE_FONCTIONNELLE_JARVIS_V1.md` (**INTERNE**).  
Architecture système (communications) : **Tome 7** — `docs/jarvis/bible/TOME_7_ARCHITECTURE_SYSTEME_JARVIS_V1.md` (**INTERNE**).  
Spécifications techniques (ST-001…ST-012) : **Tome 8** — `docs/jarvis/bible/TOME_8_SPECIFICATIONS_TECHNIQUES_JARVIS_V1.md` (**INTERNE**).  
Unification cognitive : `docs/jarvis/bible/JARVIS_UNIFIED_INTELLIGENCE_ARCHITECTURE.md` — entrée officielle **`JarvisCore.interact`**.  
Étape 1 (cœur) : `docs/jarvis/bible/ETAPE_1_JARVIS_CORE_UNIFIED.md`.

## 12 piliers V1 (cartographie code)

| # | Pilier | Emplacement |
|---|--------|-------------|
| 1 | Intelligence Layer | `intelligence/` |
| 2 | Memory & Personalization | `memory/` + `security/memory_permission.dart` |
| 3 | Voice First Runtime | `voice/` + `conversation/` |
| 4 | Creator Intelligence Suite | `agents/creator/` |
| 5 | Fusion Intelligence Suite | `agents/fusion/` |
| 6 | Social Intelligence Suite | `agents/social/` |
| 7 | Vision & Accessibility Suite | `agents/vision/` |
| 8 | Goal & Collaboration Engine | préparé (`intelligence/planning_engine.dart` + Fusion) |
| 9 | Live Multilingual Engine | préparé — pas d’implémentation inventée |
| 10 | Trust & Safety Engine | `security/` + Knowledge interne |
| 11 | AI Representative Mode | préparé — hors scope code V1 |
| 12 | Learning Engine | préparé — hors scope code V1 |

## Layout

```
lib/jarvis/
  core/          jarvis_core, response_manager (context re-export)
  engine/        action_engine (prep only), reasoning_engine
  action/        JarvisActionEngine, command_registry, intent_handler, funet_actions
  agents/        AgentOrchestrator + creator/social/fusion/vision
  intelligence/  Intention → CognitiveReason → Plan → Decision → Response
  conversation/  JarvisRealtimeConversationEngine (session dialogue; ≠ core/voice)
  voice/         voice_engine + runtime/ (VoiceRuntimeManager)
  integrations/  azure speech
  memory/        temporary / user / system / storage + memory_manager
  context/       context_manager, context_analyzer, conversation_context
  knowledge/     public_knowledge, internal_knowledge
  security/      permission_manager, memory_permission
  models/        jarvis_models
  jarvis.dart    barrel export
```

Root `jarvis/knowledge/` remains **documentation** JSON/md (public/internal bible files).

## Voice + Azure

```
Mic → VoiceEngine → Azure STT → JarvisCore → Azure TTS → Audio
```

Config: `--dart-define=AZURE_SPEECH_KEY=...` / `AZURE_SPEECH_REGION=...`  
See `integrations/azure/README.md`. Mock mode when keys are absent.

## Action Engine (FUNET)

```
Utterance → IntentHandler → CommandRegistry → FunetActions → FUNET UI
```

Starter commands: `OPEN_HOME`, `OPEN_CHAT`, `OPEN_FLOW`, `OPEN_PROFILE`, `SEARCH_USER`.  
Add new commands via `CommandRegistry` — Core internals stay untouched.  
Live tabs/search: `lib/jarvis/action/funet_root_bridge.dart` (`FunetRootNavigationBridge`).

## Intelligence Layer

```
Utterance → IntentionAnalyzer → CognitiveReasoningEngine → Planning → Decision → Response
         ↘ AgentOrchestrator / ActionEngine (safe only; publish needs confirm)
```

See `intelligence/README.md`. Core `ReasoningEngine` (greeting/FAQ) is unchanged.

## Realtime Conversation

```
Utterance → Session/Dialogue → IntelligenceLayer → interruptible TTS
```

Class: `JarvisRealtimeConversationEngine` — does **not** replace  
`lib/core/voice/realtime_conversation_engine.dart` (UI product loop).  
See `conversation/README.md`.

## Voice Runtime

```
VoiceRuntimeManager → Mic/Audio session → VoiceEngine → Conversation → Intelligence
```

States: stopped · standby · listening · processing · responding · error.  
See `voice/runtime/README.md`. Does not replace `core/voice/JarvisVoiceState`.

## Agent Orchestrator (specialized engines)

```
Utterance → AgentRouter → AgentRegistry → Specialized Agent (stub)
```

See `agents/README.md`. Independent of Core; Action Engine keeps navigation.  
Agents: Creator, Social Knowledge, Fusion, Vision (analyzer + Azure connector mock).  
See agent READMEs under `agents/*/README.md`.

## Memory + Context (Tome 0)

- Temporary: session only (commands / immediate context)
- User: authorized preferences only — **consent required**; no private disk store
- System: public FUNET/JARVIS facts — never private user data
- Context Analyzer: resolves follow-ups (« Ferme-le », « Change la photo »)

## Cycle

`FUNET → JarvisCore.handle(request) → message + prepared action`  
`JarvisActionEngine.handleUtterance / executePlan → FUNET navigation`  
`AgentOrchestrator.handleUtterance → specialized agent result`

## Not in this phase

Wake word, full Creator/Social/Fusion/Vision execution, durable private user databases.
