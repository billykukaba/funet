# Vision Engine (JARVIS)

## Objectif

Comprendre des **informations visuelles autorisées** (images / éléments partagés) pour FUNET, dans le respect Tome 0 et Bible Q137 (orientation Azure Vision).

## Analyse préalable

| Existant | Décision |
|----------|----------|
| `vision_engine.dart` (stub) | **Amélioré** — pas de second moteur |
| Azure Speech (`integrations/azure`) | Réutilisé comme modèle de config (dart-define) |
| `jarvis_core` Azure Vision (Python) | Non dupliqué — connecteur Flutter mock/local |
| Creator / Fusion | Conservés — Vision peut **appeler** Creator |

## Flux

```
Demande visuelle
  → AgentOrchestrator (VISION_ENGINE)
  → VisionEngine
      → VisualContext (Context + Memory permissionné)
      → ImageAnalyzer
      → VisionConnector (Azure Vision mock / futur)
      → [optionnel] CreatorEngine (aide publication)
  → AgentResult
```

## Modules

| Fichier | Rôle |
|---------|------|
| `vision_engine.dart` | Coordination |
| `image_analyzer.dart` | Analyse structurelle image (foundation) |
| `visual_context.dart` | Pourquoi analyser (écran, objectif) |
| `vision_connector.dart` | Préparation Azure AI Vision |

## Sécurité

- Pas de clés dans le code (`AZURE_VISION_KEY` / region via dart-define).
- Caméra : **refus** sans permission explicite.
- Pas d’upload d’image privée vers le cloud en mode mock.
- Memory utilisateur seulement si autorisé.

## Voix + UI (parallèle)

| Voix | UI FUNET |
|------|----------|
| analyse cette image | Flow / galerie / preview |
| aide publication + image | Publish composer (via Creator) |
| accès caméra | Permission système Android/Web |

## Config Azure Vision

```bash
--dart-define=AZURE_VISION_KEY=...
--dart-define=AZURE_VISION_ENDPOINT=https://....cognitiveservices.azure.com/
--dart-define=AZURE_VISION_MOCK=true
```

Mock automatique si clé / endpoint absents.

## Hors scope

Appel REST Azure Vision live, OCR production, modération vidéo complète.
