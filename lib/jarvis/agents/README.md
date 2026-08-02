# Jarvis Agent Orchestrator (FUNET)

## Objectif

Router une intention utilisateur vers un **agent spécialisé** (Creator, Social Knowledge, Fusion, Vision), sans remplacer Jarvis Core, Voice, Action, Memory ou Context.

Alignement Bible (Tome 5) : Creator Engine, Social Knowledge Engine, Fusion Engine, Vision Engine.

## Flux

```
Utterance / Intent
    → AgentRouter (domaine)
    → AgentRegistry
    → AgentOrchestrator
    → Specialized Agent (stub → futur moteur)
    → AgentResult (public-safe)
```

Complémentaire de l’**Action Engine** (navigation FUNET : Home/Chat/Flow/…).  
L’orchestrateur ne pilote pas les onglets ; il choisit le moteur cognitif métier.

## Modules

| Chemin | Rôle |
|--------|------|
| `orchestrator/agent_router.dart` | Phrase → domaine / agent |
| `orchestrator/agent_registry.dart` | Registre des agents |
| `orchestrator/agent_orchestrator.dart` | Sécurité + appel + résultat |
| `creator/` | Creator Engine + analyzer / assistant / context |
| `social/` | Social Knowledge + trend / insight / community |
| `fusion/` | Fusion Engine + event / participants / analyzer |
| `vision/` | Vision Engine + image analyzer / context / Azure connector |

See `creator/README.md`, `social/README.md`, `fusion/README.md`, `vision/README.md`.

## Sécurité (Tome 0 + public/interne)

- Permissions via `PermissionManager` / refus interne.
- Pas d’accès Memory utilisateur sans `MemoryPermission`.
- Context Manager optionnel (situation courante).
- Réponses stubs **public-safe** uniquement ; pas de fuite Tome 5 interne.
- Aucune collecte PII ; pas de stockage privé.

## Voix + UI (parallèle)

| Domaine | Voix (ex.) | UI FUNET (ex.) |
|---------|------------|----------------|
| Creator | « crée une vidéo / publication » | Publish / Flow create |
| Social | « analyse une tendance » | Tendance / Classement |
| Fusion | « résume cette Fusion » | Fusion call / notes |
| Vision | « analyse cette image » | Flow média / modération |

Les stubs n’ouvrent pas encore l’UI ; le câblage se fera agent par agent sans casser l’existant.

## Indépendance / réversibilité

- Aucune modification obligatoire de Jarvis Core pour fonctionner.
- Agents ajoutables via `AgentRegistry.register`.
- Désactivation = ne pas exporter / ne pas injecter l’orchestrateur.

## Hors scope (cette phase)

Implémentation complète Creator/Social/Fusion/Vision, Azure Vision live, résumé Fusion réel.
