# Fusion Engine (FUNET façade) — Phases 7–10

## Frontière

| Couche | Rôle |
|--------|------|
| **jarvis-core** `app/fusion_action/` | **Cerveau** : Intent → Context → Plan → Agents → Result |
| **FUNET** `lib/jarvis/agents/fusion/` | Façade + `FusionSessionOps` + `FusionCoreClient` |
| **FUNET** `lib/features/fusion/` | UI + `FunetLiveFusionSessionOps` |

`context_fusion_engine` (Core) = fusion cognitive — **≠** produit Fusion.

Doc finale : `docs/fusion/FUSION_FINAL.md`

## Agents spécialisés (JARVIS Core — pas de FusionSuperAgent)

1. FusionOrchestrator  
2. FusionIntentAgent  
3. FusionContextAgent  
4. FusionParticipantAgent  
5. FusionRoomAgent  
6. FusionStageAgent  
7. FusionMediaAgent  
8. FusionActivityAgent  
9. FusionCommunicationAgent  
10. FusionCollaborationAgent  
11. FusionMemoryAgent (adapter MemoryEngine)  
12. FusionSummaryAgent (Conversation Intelligence)  
13. FusionAutomationAgent (AutonomousActionEngine)  
14. FusionSafetyPermissionAgent  

## Bridge HTTP (Phase 10)

`FusionCoreClient` → `/fusion_action/orchestrate` · `/plan` · `/intent` ·
`/context` · `/recap` · `/events` · `/automations`

`FusionEngine(preferCore: true, coreClient: …)` tente Core puis retombe
sur la façade locale si indisponible.

Voice et Text partagent le même Intent path (pas d’architecture parallèle).

## Automatisations (session)

Triggers : `FusionStarted`, `FusionEnded`, `RoomClosed`, …  
Persistance optionnelle via **AutonomousActionEngine** (pas de second scheduler).
