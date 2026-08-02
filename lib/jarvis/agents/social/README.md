# Social Knowledge Engine (JARVIS)

## Objectif

Analyser les **connaissances sociales autorisées / publiques** de FUNET (tendances, insights de publication publics, communauté) pour aider utilisateurs et créateurs.

Alignement Bible Tome 5 : Social Knowledge Engine (Q91–Q100, Q168).

## Analyse préalable

| Existant | Décision |
|----------|----------|
| `social_knowledge_engine.dart` (stub) | **Amélioré** — pas de second moteur |
| Creator `analyse mon contenu` | Conservé (brouillon personnel) |
| `analyse cette publication` | **Social Content Insight** (perf / engagement publics) |
| Tendance / Classement UI FUNET | Conservés — bridge optionnel |
| Messages privés / Chat | **Jamais** accessibles |

## Flux

```
Demande sociale
  → AgentOrchestrator / AgentRouter (SOCIAL_KNOWLEDGE_ENGINE)
  → SocialKnowledgeEngine
      → TrendAnalyzer | ContentInsight | CommunityAnalyzer
  → AgentResult (public-safe)
```

## Modules

| Fichier | Rôle |
|---------|------|
| `social_knowledge_engine.dart` | Coordination + sécurité |
| `trend_analyzer.dart` | Tendances / sujets populaires |
| `content_insight.dart` | Engagement publication (données autorisées) |
| `community_analyzer.dart` | Intérêts / évolution communauté |

## Sécurité (Tome 0)

- Uniquement signaux **publics** ou explicitement autorisés.
- Refus : messages privés, DM, conversations, données internes (Tome 5).
- Memory utilisateur seulement si `allowUserMemory` + permission.
- Pas de profilage caché.

## Voix + UI (parallèle)

| Voix | UI FUNET |
|------|----------|
| contenus / sujets populaires | Tendance / Classement |
| analyse publication | Carte publication / Tendance detail |
| tendance FUNET | Tendance fullscreen |

## Lien Creator Engine

Social peut suggérer un insight public ; Creator reste le moteur d’écriture / amélioration. Pas de fusion des deux engines.

## Hors scope

API analytics live, scraping privé, lecture Chat, ranking payant truqué.
