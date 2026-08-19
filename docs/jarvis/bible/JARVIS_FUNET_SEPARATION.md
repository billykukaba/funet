# Séparation JARVIS ↔ FUNET — architecture d'intégration

## Objectif

```text
                 JARVIS CORE (serveur / cerveau / OS)
                              │
                     Public Integration API
                     (/v1/jarvis/turn, …)
    ───                      │
                 ┌────────────┼────────────┐
                 │            │            │
                 ▼            ▼            ▼
            JarvisClient  App B Client  App C Client
                 │
                 ▼
               FUNET (UI)
```

## Flutter (FUNET — client)

| Couche | Emplacement |
|--------|-------------|
| Client public HTTP | `lib/core/jarvis/client/jarvis_client.dart` |
| Transport | `lib/core/jarvis/jarvis_api_client.dart` |
| Action executor | `lib/core/jarvis/jarvis_action_executor.dart` |
| Adapter navigation | `lib/core/jarvis/integration/` |
| Runtime offline | `lib/core/jarvis/funet_jarvis_runtime.dart` (fallback) |
| Contrats host + fallback on-device | `packages/jarvis_sdk/` |

## Python (JARVIS Core — serveur)

| Couche | Emplacement |
|--------|-------------|
| Integration API | `app/public_api/` → `/v1/jarvis/*` |
| Core façade | `app/jarvis_core/core_engine.py` |
| Host FUNET | `app/hosts/funet/adapter.py` |
| Contrats génériques | `app/host/protocols.py` |
| Knowledge officielle | `app/official_knowledge/` + `data/knowledge/` |
| Tomes / Bible | `docs/tomes/` + `docs/policies/` |
| Compat | `/jarvis/core`, `/jarvis/assistant`, `/jarvis/command`, `/chat/*` |

## Connaissances FUNET

```text
FUNET (source produit)
  jarvis/knowledge/public/funet_history.json
  docs/jarvis_bible/public/tome_2_histoire_funet.md
        ↓  scripts/sync_funet_public_knowledge.py
JARVIS Core
  data/knowledge/funet_public/
  data/knowledge/public/funet_history.json  (runtime)
        ↓
OfficialKnowledgeBase → /v1/jarvis/turn
```

## Règle de non-couplage

- FUNET ne parle à JARVIS que via **JarvisClient** / codes d'action.
- JARVIS Core n'importe jamais les pages / widgets FUNET.
- `jarvis_sdk` n'est **pas** le serveur : contrats + offline uniquement.
- Canon Tomes JARVIS = dépôt `jarvis_core` (les copies FUNET sont des pointeurs).
