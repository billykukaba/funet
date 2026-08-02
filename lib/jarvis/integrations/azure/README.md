# Azure Speech — FUNET / JARVIS

Never commit real keys.

## Dart / Flutter (`--dart-define`)

```bash
flutter run \
  --dart-define=AZURE_SPEECH_KEY=YOUR_KEY \
  --dart-define=AZURE_SPEECH_REGION=westeurope \
  --dart-define=AZURE_SPEECH_LANGUAGE=fr-FR \
  --dart-define=AZURE_SPEECH_VOICE=fr-FR-DeniseNeural
```

Without keys, Jarvis Voice Engine runs in **mock mode** (safe for CI).

Optional force mock:

```bash
--dart-define=AZURE_SPEECH_MOCK=true
```

## Pipeline

Microphone → Voice Engine → Azure STT → Jarvis Core → Azure TTS → Audio
