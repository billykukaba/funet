# Voice Runtime Manager (JARVIS)

## Objectif

Chef d’orchestre des composants vocaux de la fondation `lib/jarvis/` :

Wake Word (préparé) · Voice Engine · STT/TTS Azure · Realtime Conversation · états micro/session.

## Analyse préalable

| Existant | Décision |
|----------|----------|
| `lib/jarvis/voice/voice_engine.dart` | **Réutilisé** — non remplacé |
| `JarvisRealtimeConversationEngine` | **Coordonné** par le Runtime |
| `lib/core/voice/JarvisVoiceState` | **Conservé** (UI produit) — Runtime a son propre state foundation |
| Wake Word | Stub / interface — prêt pour phase suivante |

## Flux

```
VoiceRuntimeManager.startSession()
  → VoiceStateManager (veille → écoute)
  → MicrophoneManager.open (si permission)
  → AudioSessionManager.activate
  → VoiceEngine.startListening
  → JarvisRealtimeConversationEngine.startSession
  → (WakeWord armé en veille)

handleUtterance / process
  → state: traitement → réponse
  → Conversation + Intelligence + TTS

endSession()
  → stop TTS, close mic, deactivate audio, release VoiceEngine
```

## Modules

| Fichier | Rôle |
|---------|------|
| `voice_runtime_manager.dart` | Coordination |
| `voice_state_manager.dart` | États runtime |
| `microphone_manager.dart` | Micro + permissions + recovery |
| `audio_session_manager.dart` | Session audio / interruptions OS |

## Sécurité / ressources

- Micro **fermé** hors écoute active.
- Pas de clés Azure dans le runtime (délègue à Voice Engine / config existante).
- Libération propre à `endSession` / `dispose`.

## Web + Mobile

Contrats injectables (`MicrophoneManager`, `AudioSessionManager`) — implémentations device plus tard ; mock/foundation pour tests Web+Android.

## Hors scope

Wake Word ML, boucle `core/voice/RealtimeConversationEngine` UI, Focus audio natif iOS/Android live.
