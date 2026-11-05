# FUSION FINAL — Architecture & Validation (Phases 1–10)

Document de finalisation. Complète `FUSION_MASTER_ARCHITECTURE_PHASE_1.md`
et les README modules — ne les contredit pas.

## ARCHITECTURE

```
FUNET (UI / UX / Bridge / Contracts)
        ↕  FusionCoreClient + FusionSessionOps + FusionFunetBridge
OMNI CORE (Intent / Context / Agents / Action / Memory / Automation)
```

| Couche | Responsabilité |
|--------|----------------|
| FUNET `lib/features/fusion/` | Pages, widgets, navigation, états visuels |
| FUNET `lib/omni/agents/fusion/` | Façade locale + SessionOps + bridge HTTP |
| omni-core `app/fusion_action/` | Intelligence Fusion complète |

`context_fusion_engine` (Core) = fusion **cognitive** — ≠ produit Fusion.

## AGENTS (OMNI Core — 14 spécialisés, pas de FusionSuperAgent)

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

## ACTIONS

Exemples (Action Layer) : createRoom, moveParticipant, addToStage,
startPoll, setCaptions, setTranslation, requestSummary, remember,
createTask, createAutomation, exportRecap, deleteRecap…

Exécution UI réelle via `FunetLiveFusionSessionOps` (FUNET).
Core renvoie plans / résultats structurés ; ne peint pas Flutter.

## CONTEXT

| Niveau | Contenu | Isolation |
|--------|---------|-----------|
| Session | Snapshot Fusion (rooms, stage, activité…) | SessionStore |
| Shared | Faits explicitement partagés en session | Visibility SHARED |
| Private | Notes / mémoire utilisateur | MemoryEngine + user_id |
| Persistent | Souvenirs explicites « souviens-toi » | MemoryEngine PERSISTENT |
| Universal | ContextEngine topic/task/project + surface | Adapter only |

Surface switching : `FusionPlanRequest.surface` + active fusion_id.

## MEMORY

Réutilise **MemoryEngine** existant. `FusionSessionStore` = éphemère session.
Aucun Memory Engine parallèle.

## SECURITY

Rôles : HOST · CO_HOST · PARTICIPANT · AUDIENCE  
Gate : `FusionPermissionGate` + Safety agent.  
PRIVATE A ↛ B dans la même Fusion.

## RECAP

QUICK / STANDARD / DETAILED → sujets, décisions, tâches (filtrées
utilisateur), questions ouvertes, événements, participants, timeline.

## AUTOMATION

Triggers session (FusionStarted, FusionEnded, …) → Action → FUNET.
Persistance optionnelle via AutonomousActionEngine / Scheduler — pas
de second scheduler Fusion.

## VOICE + TEXT

Même pipeline Intent. STT/TTS/wake-word : contrats préparés ; moteurs
vocaux plateforme hors scope si non branchés.

## INTÉGRATIONS SURFACES

| Surface | Hook existant |
|---------|---------------|
| Chat | `conversation_page` → Setup / Call |
| Home | invitations + recommendation → Setup |
| Flow | partage futur via systèmes FUNET (pas Creator ici) ; LiveFusion ≠ produit Fusion |
| Moi / Settings | `fusion_settings_data` préférences UI |
| Publish | entrée Setup depuis composer |

## LIMITES ACTUELLES (simulé / non branché)

- WebRTC / caméra / micro réseau réel
- Sync média multi-device
- STT/TTS/traduction runtime réelle (UI + intents prêts)
- HTTP Core optionnel (`preferCore`) — façade locale offline par défaut
- Certaines activités / Creator share = contrats seulement

## CONTRATS CLÉS

IntentRequest (via FusionPlanRequest) · Context (FusionSessionSnapshot /
FusionUniversalContext) · ActionRequest/Result · Confirmation · Permission ·
Progress · FusionRecap · Task · Decision · OpenQuestion · Automation · Error

FUNET payload : `FusionSessionContext.toCorePayload()`.
