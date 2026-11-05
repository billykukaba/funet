# Étape 1 — OMNI Core + Unified Intelligence Core

**Interne.** Tomes 0, 5, 6, 7, 8 + Unified Intelligence Architecture.

## Périmètre

Construit / consolidé **uniquement** le cœur.  
**Non développé** dans cette étape : Memory Engine, Voice Runtime, suites Creator/Fusion/Vision/Social, Learning (hooks seulement).

## Mapping livrables → code

| Livrable | Décision | Emplacement |
|----------|----------|-------------|
| OMNI Core (entrée unique) | **Amélioré** | `lib/omni/core/omni_core.dart` → `interact()` |
| Unified Intelligence Core | **Réutilisé** | `IntelligenceLayer` via `OmniUnifiedIntelligence` |
| Identity Layer | **Créé** | `lib/omni/identity/` |
| Context Engine | **Réutilisé** | `lib/omni/context/` (`ContextManager`) |
| Reasoning Engine | **Réutilisé** | Core `ReasoningEngine` + `CognitiveReasoningEngine` |
| Omni Orchestrator | **Créé (façade)** | `lib/omni/orchestrator/` → wrappe `AgentOrchestrator` |
| Action Gateway | **Créé (façade)** | `lib/omni/action/action_gateway.dart` |

## Flux officiel

```text
FUNET / Voix / Texte
    → OmniCore.interact
        → Identity + Context + Core Reasoning
        → (si unknown) Unified Intelligence Core
        → Orchestrator (capacités)
        → Action Gateway → FUNET
```

## Tests

`test/omni/etape1_core_foundation_test.dart` + régression core / unified / intelligence.
