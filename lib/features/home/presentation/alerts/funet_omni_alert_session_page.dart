import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/messaging/message_action_service.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/voice/background_voice_service.dart';
import 'package:funet/features/home/presentation/alerts/funet_phone_alert.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

typedef FunetOmniSpeaker = Future<void> Function(String text);

/// Session vocale bornée à une alerte. Le texte privé reste caché
/// tant que la personne n’autorise pas la lecture.
class FunetOmniAlertSessionPage extends StatefulWidget {
  const FunetOmniAlertSessionPage({
    super.key,
    required this.alert,
    this.speaker,
    this.sendReply,
  });

  final FunetPhoneAlert alert;
  final FunetOmniSpeaker? speaker;
  final Future<MessageActionResult> Function(String text)? sendReply;

  @override
  State<FunetOmniAlertSessionPage> createState() =>
      _FunetOmniAlertSessionPageState();
}

class _FunetOmniAlertSessionPageState extends State<FunetOmniAlertSessionPage> {
  late final FunetOmniAlertController _controller;
  late final TextEditingController _field;
  late FunetOmniAlertStep _step;
  Timer? _timer;
  stt.SpeechToText? _speech;
  var _deactivated = false;
  String? _micNote;

  @override
  void initState() {
    super.initState();
    _field = TextEditingController();
    _controller = FunetOmniAlertController(
      alert: widget.alert,
      sendReply: widget.sendReply ??
          (text) => MessageActionService.instance.sendTextMessage(
                conversationId: widget.alert.conversationId ?? '',
                text: text,
              ),
    );
    _step = _controller.start();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speak(_step.speech));
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_speech?.stop() ?? Future<void>.value());
    _field.dispose();
    super.dispose();
  }

  Future<void> _speak(String text) async {
    final speaker = widget.speaker;
    try {
      if (speaker != null) {
        await speaker(text);
        return;
      }
      await BackgroundVoiceService.instance.textToSpeech.speakAndWait(text);
    } catch (_) {}
  }

  Future<void> _apply(String utterance) async {
    final step = await _controller.hear(utterance);
    if (!mounted) return;
    setState(() => _step = step);
    await _speak(step.speech);
    if (step.phase == FunetOmniAlertPhase.confirming ||
        step.phase == FunetOmniAlertPhase.closed) {
      _armDeactivate();
    }
  }

  void _armDeactivate() {
    _timer ??= Timer(FunetOmniAlertController.deactivateAfter, () {
      if (!mounted) return;
      setState(() => _deactivated = true);
      final navigator = Navigator.of(context);
      if (navigator.canPop()) navigator.pop();
    });
  }

  Future<void> _listen() async {
    try {
      final speech = _speech ??= stt.SpeechToText();
      final ready = await speech.initialize();
      if (!ready || !mounted) {
        setState(() {
          _micNote = 'Le micro n’est pas disponible. Tu peux écrire.';
        });
        return;
      }
      await speech.listen(
        onResult: (result) {
          if (!result.finalResult || !mounted) return;
          _field.text = result.recognizedWords;
          unawaited(_apply(_field.text));
        },
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _micNote = 'Le micro n’est pas disponible. Tu peux écrire.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final alert = widget.alert;
    return Scaffold(
      key: const Key('funet-omni-alert-session'),
      backgroundColor: FunetColors.background,
      appBar: AppBar(
        backgroundColor: FunetColors.background,
        foregroundColor: Colors.white,
        title: const Text('OMNI · cette alerte'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const Text(
              'Actif seulement pour cette alerte.',
              style: TextStyle(color: FunetColors.secondary, fontSize: 13),
            ),
            if (alert.demonstration) ...[
              const SizedBox(height: 12),
              const Text(
                'Démonstration. Aucun message n’est arrivé par le réseau.',
                key: Key('funet-omni-alert-demo'),
                style: TextStyle(color: Colors.white70, height: 1.35),
              ),
            ],
            const SizedBox(height: 18),
            Text(
              _deactivated
                  ? 'OMNI est désactivé pour cette alerte.'
                  : _step.speech,
              key: const Key('funet-omni-alert-speech'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (_step.privateVisible && !_deactivated) ...[
              const SizedBox(height: 16),
              Text(
                alert.privateBody ?? '',
                key: const Key('funet-omni-alert-private'),
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
            ],
            if (_micNote != null) ...[
              const SizedBox(height: 12),
              Text(
                _micNote!,
                style: const TextStyle(color: Colors.white70),
              ),
            ],
            const SizedBox(height: 24),
            TextField(
              key: const Key('funet-omni-alert-utterance'),
              controller: _field,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'il a dit quoi, ou écris-lui …',
                hintStyle: const TextStyle(color: Colors.white38),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.white24),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: FunetColors.primary),
                ),
              ),
              onSubmitted: _apply,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  key: const Key('funet-omni-alert-authorize'),
                  onPressed: () => _apply('il a dit quoi'),
                  child: const Text('Autoriser la lecture'),
                ),
                OutlinedButton(
                  key: const Key('funet-omni-alert-mic'),
                  onPressed: _listen,
                  child: const Text('Parler'),
                ),
                FilledButton(
                  key: const Key('funet-omni-alert-submit'),
                  onPressed: () => _apply(_field.text),
                  child: const Text('Envoyer la phrase'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class FunetOmniAlertUnavailablePage extends StatelessWidget {
  const FunetOmniAlertUnavailablePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('funet-omni-alert-unavailable'),
      backgroundColor: FunetColors.background,
      appBar: AppBar(
        backgroundColor: FunetColors.background,
        foregroundColor: Colors.white,
        title: const Text('OMNI · alerte'),
      ),
      body: const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Cette alerte n’est plus en mémoire. FUNET était fermé et aucun '
            'serveur ne l’a renvoyée. OMNI n’a rien lu et n’a rien envoyé.',
            key: Key('funet-omni-alert-unavailable-copy'),
            style: TextStyle(color: Colors.white, fontSize: 18, height: 1.4),
          ),
        ),
      ),
    );
  }
}
