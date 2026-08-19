# Fusion Engine (JARVIS)

## Objectif

Intelligence spécialisée pour les expériences **Fusion** FUNET : création d’événement, participants (avec permissions), résumé / analyse post-session.

Alignement Bible Tome 5 : Fusion Engine (Q111–Q120).

## Analyse préalable

| Existant | Décision |
|----------|----------|
| `fusion_engine.dart` (stub) | **Amélioré** — pas de second moteur |
| `FusionSetupPage` / `FusionCallPage` | Conservés — bridge optionnel |
| Action Engine `goFusion` | Navigation onglet — distinct |
| Social / Creator | Non remplacés |

## Flux

```
Demande Fusion
  → AgentOrchestrator (FUSION_ENGINE)
  → FusionEngine
      → EventManager | ParticipantManager | FusionAnalyzer
  → AgentResult (public-safe / permissionné)
```

## Modules

| Fichier | Rôle |
|---------|------|
| `fusion_engine.dart` | Coordination |
| `event_manager.dart` | Cycle événement Fusion |
| `participant_manager.dart` | Présence + permissions |
| `fusion_analyzer.dart` | Résumé / aide post-Fusion |

## Sécurité

- Participants : liste limitée aux infos autorisées ; refus si sonde privée.
- Pas d’accès messages privés / enregistrements non consentis.
- Memory utilisateur seulement si autorisé.

## Voix + UI (parallèle)

| Voix | UI FUNET |
|------|----------|
| crée une Fusion | FusionSetupPage |
| résume cette Fusion | résumé / post-call (futur) |
| montre les participants | étape participants setup / call |

## Hors scope

WebRTC réel, transcription live Azure, stockage d’enregistrements.
