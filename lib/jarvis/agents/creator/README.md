# Creator Engine (JARVIS)

## Objectif

Aider les utilisateurs à **créer, améliorer et comprendre** leurs contenus FUNET (publications, descriptions, Flow, Fusion), sans remplacer Publish UI ni Vision/Social.

Alignement Bible Tome 5 : Creator Engine (Q101–Q110).

## Analyse préalable

| Existant | Décision |
|----------|----------|
| `creator_engine.dart` (stub) | **Amélioré** — pas de second moteur |
| Publish / `FunetPostComposer` | Conservé — bridge optionnel vers UI |
| Vision Engine (images) | Séparé — Creator analyse texte/publication |
| Social Knowledge (tendances) | Séparé — Creator ne route pas les tendances |

## Flux

```
Demande créative
  → AgentOrchestrator / AgentRouter (CREATOR_ENGINE)
  → CreatorEngine
      → CreatorContext (Context Manager + Memory si autorisé)
      → ContentAnalyzer  OU  ContentAssistant
  → AgentResult (public-safe)
```

## Modules

| Fichier | Rôle |
|---------|------|
| `creator_engine.dart` | Coordination |
| `content_analyzer.dart` | Analyse texte / publication / description |
| `content_assistant.dart` | Idées, amélioration, conseils |
| `creator_context.dart` | Type de contenu, objectif, contexte publication |

## Voix + UI (parallèle)

| Voix | UI FUNET |
|------|----------|
| idée / créer publication | Publish hub / composer |
| améliorer description | Champ description composer |
| analyser mon contenu | Prévisualisation / draft |

Le bridge `CreatorFunetBridge` est no-op par défaut (réversible).

## Sécurité

- Memory utilisateur uniquement si `allowUserMemory` + permission.
- Pas de stockage privé de brouillons dans cette phase.
- Réponses public-safe uniquement.

## Hors scope (cette phase)

Génération LLM cloud, upload média réel, Azure Vision, publication automatique.
