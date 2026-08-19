# Étape 3 — Voice First Runtime (FUNET host)

Canon Core : `jarvis_core/docs/integration/ETAPE_3_VOICE_FIRST_RUNTIME.md`

## Rôle FUNET

- Micro + permissions + STT local (latence)
- Lecture TTS locale (`flutter_tts`)
- Exécution des `action` (navigation, publish HITL…)
- Client HTTP : `JarvisClient.sendVoiceUtterance`, wake/session

## Interdit côté FUNET

- Moteur vocal Core, logique wake brain, STT/TTS cloud métier

## Point d’entrée

`RealtimeConversationEngine` → `sendCommand` puis `sendVoiceUtterance`.
