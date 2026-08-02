# Étape 1 — JARVIS Core + Unified Intelligence Core

**Interne.** Tomes 0, 5, 6, 7, 8 + Unified Intelligence Architecture.

## Périmètre

Construit / consolidé **uniquement** le cœur.  
**Non développé** dans cette étape : Memory Engine, Voice Runtime, suites Creator/Fusion/Vision/Social, Learning (hooks seulement).

## Mapping livrables → code

| Livrable | Décision | Emplacement |
|----------|----------|-------------|
| JARVIS Core (entrée unique) | **Amélioré** | `lib/jarvis/core/jarvis_core.dart` → `interact()` |
| Unified Intelligence Core | **Réutilisé** | `IntelligenceLayer` via `JarvisUnifiedIntelligence` |
| Identity Layer | **Créé** | `lib/jarvis/identity/` |
| Context Engine | **Réutilisé** | `lib/jarvis/context/` (`ContextManager`) |
| Reasoning Engine | **Réutilisé** | Core `ReasoningEngine` + `CognitiveReasoningEngine` |
| Jarvis Orchestrator | **Créé (façade)** | `lib/jarvis/orchestrator/` → wrappe `AgentOrchestrator` |
| Action Gateway | **Créé (façade)** | `lib/jarvis/action/action_gateway.dart` |

## Flux officiel

```text
FUNET / Voix / Texte
    → JarvisCore.interact
        → Identity + Context + Core Reasoning
        → (si unknown) Unified Intelligence Core
        → Orchestrator (capacités)
        → Action Gateway → FUNET
```

## Tests

`test/jarvis/etape1_core_foundation_test.dart` + régression core / unified / intelligence.
