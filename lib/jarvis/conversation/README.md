# Jarvis Realtime Conversation Engine

## Objectif

Conversation naturelle et continue : tours de parole, sessions, interruptions, état temporaire — sans mémoire permanente.

## Analyse préalable

| Existant | Décision |
|----------|----------|
| `lib/core/voice/realtime_conversation_engine.dart` | **Conservé** — boucle UI produit (STT device + API) |
| Nouveau `lib/jarvis/conversation/` | Fondation modulaire (Intelligence Layer + Voice) |
| VoiceEngine / IntelligenceLayer / Context | **Réutilisés** |

Classe : `JarvisRealtimeConversationEngine` (évite le conflit de nom avec le moteur core).

## Flux

```
Utterance / Mic (via Voice)
  → JarvisRealtimeConversationEngine
      → SessionManager
      → DialogueManager (+ ConversationState)
      → InterruptionManager
      → IntelligenceLayer / ContextManager
      → (optionnel) TTS interruptible
  → ConversationTurnResult
```

## Modules

| Fichier | Rôle |
|---------|------|
| `realtime_conversation_engine.dart` | Coordination |
| `dialogue_manager.dart` | Tours, références (« lui », corrections) |
| `session_manager.dart` | Ouverture / fermeture session |
| `interruption_manager.dart` | Stop TTS / reprise écoute |
| `conversation_state.dart` | Sujet, dernière action, objectif (session only) |

## Sécurité

- État **temporaire** uniquement (session).
- Pas de stockage permanent de dialogues privés.
- Memory Manager seulement avec permission (via Intelligence Layer).

## Voix + UI

Équivalent UI : bouton Stop / micro (comme le moteur core). Ce module prépare la logique testable sans Widgets.

## Hors scope

Remplacer `core/voice/RealtimeConversationEngine`, WebRTC, barge-in hardware.
