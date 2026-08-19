# Jarvis Intelligence Layer (FUNET)

## Objectif

Couche cognitive supérieure : comprendre, raisonner, planifier, décider et formuler une stratégie de réponse — **sans** remplacer Jarvis Core, Action Engine, Agent Orchestrator ni les agents.

Alignement Bible Tome 5 : comprendre → réfléchir → planifier → agir (avec Human-in-the-Loop).

## Analyse préalable

| Existant | Décision |
|----------|----------|
| `engine/reasoning_engine.dart` (`ReasoningEngine`) | **Conservé** — intents Core (greeting, FAQ, nav) |
| `intelligence/reasoning_engine.dart` | **Nouveau** — `CognitiveReasoningEngine` (situation) |
| Agent Orchestrator / Action Engine | Réutilisés par la couche, non dupliqués |
| Context / Memory | Injectés ; Memory user seulement si autorisé |

## Flux

```
Input
  → (optionnel) Jarvis Core
  → IntelligenceLayer
      → IntentionAnalyzer
      → CognitiveReasoningEngine
      → PlanningEngine
      → DecisionEngine
      → ResponseStrategy
      → AgentOrchestrator / JarvisActionEngine (si sûr)
  → IntelligenceResult
```

## Modules

| Fichier | Classe | Rôle |
|---------|--------|------|
| `intelligence_layer.dart` | `IntelligenceLayer` | Coordination |
| `intention_analyzer.dart` | `IntentionAnalyzer` | Intention réelle + corrections |
| `reasoning_engine.dart` | `CognitiveReasoningEngine` | Analyse de situation |
| `planning_engine.dart` | `PlanningEngine` | Objectif → étapes |
| `decision_engine.dart` | `DecisionEngine` | Action / confirmation |
| `response_strategy.dart` | `ResponseStrategy` | Formulation de réponse |

## Sécurité (Tome 0)

- Actions sensibles (`publier`, suppressions…) → **confirmation obligatoire**.
- Pas d’exécution automatique dangereuse.
- Refus sondes internes / données privées.
- Séparation public / interne respectée.

## Voix + UI

Même cycle pour texte et voix ; les propositions (ex. « Publier maintenant ? ») doivent avoir un équivalent UI (bouton confirmer / annuler).

## Hors scope

Modèle IA propriétaire, LLM cloud, exécution auto de publications.
