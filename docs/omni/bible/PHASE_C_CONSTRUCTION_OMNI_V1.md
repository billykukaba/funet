# Phase C — Construction OMNI V1

**Interne.** Suivre Tomes 0, 5, 6 (**validé**), 7, 8.  
Ne pas coder les 12 piliers en parallèle.

## Statut

| Phase | Contenu | État |
|-------|---------|------|
| **C.1** Fondation (Core, context, communication, config) | Stabilisée | **OK** |
| **C.2** Intelligence Layer + **Unified Intelligence** | ST-001 + façade unique | **OK (unification)** |
| C.3 Memory & Personalization | Enrichir ST-002 | Suivante |
| C.4 Voice First Runtime | Enrichir ST-003 | Après C.3 |
| C.5 Action Engine FUNET | Bridges live + voix/UI | Après C.4 |
| C.6 Agents (un par un) | ST-004… puis préparés | Après C.5 |

## C.1 — Réalisé

- Restauration chemins produit vidés : `lib/core/omni/context_engine.dart`, `omni_models.dart`, `omni_action_executor.dart`, mic widgets ; `FunetApiEndpoints`.
- Core utilise le **contexte** (`expandedText` / goals) dans `OmniCore.handle`.
- `ContextManager.attachMemory` propage vers `ContextAnalyzer`.
- Alignement **profil** : `OmniPreparedAction.openProfile` + Reasoning / ActionEngine Core.
- Follow-up « Ferme-le » : préparation fermeture (sans fausse ouverture).
- Tests : `test/omni/omni_core_test.dart` étendu.

## C.2 — Unification (réalisé)

- Doc : `OMNI_UNIFIED_INTELLIGENCE_ARCHITECTURE.md`
- Entrée unique : `OmniUnifiedIntelligence.respond` (réutilise `IntelligenceLayer`, pas de 2e cerveau)
- Capacités internes via `AgentOrchestrator` + mémoire/contexte partagés
- Voix unique : `ResponseStrategy.toOmniVoice`
- Intentions enrichies (Flow / Fusion / audience / live)
- Tests : `test/omni/unified_intelligence_test.dart`

## Étape 1 — Core + UIC (réalisé)

Voir `ETAPE_1_OMNI_CORE_UNIFIED.md`. Entrée officielle : **`OmniCore.interact`**. Identity + ActionGateway + OmniOrchestrator (façades). Suites Memory/Voice non développées (slots préparés).

## Config générale

| Config | Emplacement |
|--------|-------------|
| API Omni (Web / émulateur / device) | `lib/core/network/funet_api_endpoints.dart` + `OMNI_API_BASE_URL` |
| Azure Speech | `lib/omni/integrations/azure/` + dart-define |

## Prochaine étape

**C.3** — Memory & Personalization (ST-002), sans mémoire séparée par capacité.  
Dialogue : préférer `OmniUnifiedIntelligence.respond` (voir `OMNI_UNIFIED_INTELLIGENCE_ARCHITECTURE.md`).
