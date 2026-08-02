import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/voice/speech_to_text_service.dart';
import 'package:funet/core/widgets/funet_smart_input.dart';
import 'package:funet/features/home/presentation/widgets/funet_sheet.dart';

/// Résultat du panneau Voice Pulse (STT — pas d’enregistrement fichier brut).
class FunetVoicePulseResult {
  const FunetVoicePulseResult({
    required this.transcript,
    this.cancelled = false,
    this.sendImmediately = false,
    this.duration = Duration.zero,
  });

  final String transcript;
  final bool cancelled;
  final bool sendImmediately;
  final Duration duration;
}

/// Bouton micro identité FUNET Voice Pulse (repos).
class FunetVoicePulseButton extends StatelessWidget {
  const FunetVoicePulseButton({
    super.key,
    required this.onPressed,
    this.enabled = true,
    this.listening = false,
    this.size = 44,
    this.whiteCircle = false,
  });

  final VoidCallback? onPressed;
  final bool enabled;
  final bool listening;
  final double size;
  /// Chat IA : fond blanc + icône sombre (logique vocale inchangée).
  final bool whiteCircle;

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    final fill = whiteCircle
        ? Colors.white
        : FunetColorRoles.neutralSurface;
    final borderColor = whiteCircle
        ? Colors.transparent
        : (listening
            ? FunetColorRoles.activeNavBorder
            : FunetColorRoles.activeNavBorder.withOpacity(0.55));
    final iconColor = whiteCircle
        ? (enabled ? const Color(0xFF121212) : const Color(0xFF9E9E9E))
        : (enabled
            ? FunetColorRoles.textPrimary
            : FunetColorRoles.neutralIcon);

    return Semantics(
      button: true,
      label: listening ? 'Jarvis écoute' : 'Commencer la saisie vocale',
      child: Tooltip(
        message: listening ? 'Écoute en cours…' : 'Saisie vocale FUNET',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onPressed : null,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: size,
              height: size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedContainer(
                    duration: FunetMotion.duration(
                      context,
                      FunetMotion.standard,
                    ),
                    width: size - 4,
                    height: size - 4,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: fill,
                      border: Border.all(
                        color: borderColor,
                        width: whiteCircle ? 0 : 1.2,
                      ),
                      boxShadow: whiteCircle
                          ? [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.14),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                  ),
                  if (listening && !reduce) _PulseRing(size: size - 2),
                  FunetIcon(
                    listening ? FunetSymbols.graphicEq : FunetSymbols.mic,
                    size: 20,
                    color: iconColor,
                  ),
                  if (!whiteCircle)
                    Positioned(
                      bottom: 6,
                      child: _MiniBars(active: listening && !reduce),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PulseRing extends StatefulWidget {
  const _PulseRing({required this.size});

  final double size;

  @override
  State<_PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<_PulseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = 0.85 + (_c.value * 0.15);
        return Transform.scale(
          scale: t,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: FunetColorRoles.activeNavBorder.withOpacity(0.35),
                width: 1,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MiniBars extends StatelessWidget {
  const _MiniBars({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 1),
            width: 2,
            height: active ? 4.0 + i : 3,
            decoration: BoxDecoration(
              color: FunetColorRoles.activeNavBorder.withOpacity(0.7),
              borderRadius: BorderRadius.circular(1),
            ),
          ),
      ],
    );
  }
}

Future<FunetVoicePulseResult?> showFunetVoicePulseSheet(
  BuildContext context, {
  required SpeechToTextService stt,
  required FunetSmartInputMode mode,
}) {
  return showFunetSheet<FunetVoicePulseResult>(
    context,
    child: _FunetVoicePulseSheet(stt: stt, mode: mode),
  );
}

class _FunetVoicePulseSheet extends StatefulWidget {
  const _FunetVoicePulseSheet({
    required this.stt,
    required this.mode,
  });

  final SpeechToTextService stt;
  final FunetSmartInputMode mode;

  @override
  State<_FunetVoicePulseSheet> createState() => _FunetVoicePulseSheetState();
}

class _FunetVoicePulseSheetState extends State<_FunetVoicePulseSheet> {
  var _phase = _VoicePhase.listening;
  var _partial = '';
  var _finalText = '';
  var _seconds = 0;
  var _paused = false;
  Timer? _timer;
  var _cancelled = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_paused && mounted) setState(() => _seconds++);
    });
    _listen();
  }

  @override
  void dispose() {
    _cancelled = true;
    _timer?.cancel();
    widget.stt.stop();
    super.dispose();
  }

  Future<void> _listen() async {
    setState(() {
      _phase = _VoicePhase.listening;
      _paused = false;
    });

    final result = await widget.stt.listenForUtterance(
      silenceAfterSpeech: const Duration(milliseconds: 1100),
      listenFor: const Duration(seconds: 45),
      shouldContinue: () => mounted && !_cancelled && !_paused,
      onSpeechDetected: () {
        if (!mounted) return;
        setState(() {
          if (_partial.isEmpty) {
            _partial = 'Parole détectée…';
          }
        });
      },
    );

    if (!mounted || _cancelled) return;

    if (result.permissionDenied) {
      setState(() => _phase = _VoicePhase.error);
      return;
    }

    final text = (result.text ?? '').trim();
    setState(() {
      _finalText = text;
      _partial = text.isEmpty ? '' : text;
      _phase = text.isEmpty ? _VoicePhase.empty : _VoicePhase.preview;
    });
  }

  Future<void> _stop() async {
    await widget.stt.stop();
  }

  void _cancel() {
    _cancelled = true;
    widget.stt.stop();
    Navigator.of(context).pop(
      const FunetVoicePulseResult(transcript: '', cancelled: true),
    );
  }

  void _send({required bool immediately}) {
    final text =
        _finalText.trim().isNotEmpty ? _finalText.trim() : _partial.trim();
    Navigator.of(context).pop(
      FunetVoicePulseResult(
        transcript: text,
        sendImmediately: immediately,
        duration: Duration(seconds: _seconds),
      ),
    );
  }

  String get _title {
    switch (_phase) {
      case _VoicePhase.listening:
        return 'FUNET écoute…';
      case _VoicePhase.preview:
        return 'Aperçu de la transcription';
      case _VoicePhase.empty:
        return 'Aucune parole détectée';
      case _VoicePhase.error:
        return 'Microphone indisponible';
    }
  }

  @override
  Widget build(BuildContext context) {
    final display = _partial.isNotEmpty ? _partial : 'Parlez maintenant…';
    final mm = (_seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (_seconds % 60).toString().padLeft(2, '0');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FunetSheetHeader(
            title: _title,
            subtitle: 'Transcription locale · audio non enregistré en fichier',
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              FunetIcon(
                FunetSymbols.graphicEq,
                color: FunetColorRoles.activeNavBorder,
              ),
              const SizedBox(width: 8),
              Text(
                '$mm:$ss',
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (_phase == _VoicePhase.listening)
                Text(
                  _paused ? 'En pause' : 'Écoute',
                  style: TextStyle(color: FunetColorRoles.secondaryText),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: FunetColorRoles.neutralSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: FunetColorRoles.neutralBorderSubtle),
            ),
            child: Text(
              _phase == _VoicePhase.error
                  ? 'Je n’ai pas pu accéder au microphone.'
                  : display,
              style: TextStyle(
                color: _partial.isEmpty
                    ? FunetColorRoles.tertiaryText
                    : FunetColorRoles.textPrimary,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              if (_phase == _VoicePhase.listening) ...[
                OutlinedButton(
                  onPressed: _cancel,
                  child: const Text('Annuler'),
                ),
                OutlinedButton(
                  onPressed: () async {
                    setState(() => _paused = !_paused);
                    if (_paused) {
                      await widget.stt.stop();
                    } else {
                      await _listen();
                    }
                  },
                  child: Text(_paused ? 'Reprendre' : 'Pause'),
                ),
                FilledButton(
                  onPressed: _stop,
                  child: const Text('Arrêter'),
                ),
              ] else if (_phase == _VoicePhase.preview) ...[
                OutlinedButton(
                  onPressed: _cancel,
                  child: const Text('Annuler'),
                ),
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _finalText = '';
                      _partial = '';
                      _seconds = 0;
                    });
                    _listen();
                  },
                  child: const Text('Réessayer'),
                ),
                FilledButton(
                  onPressed: () => _send(immediately: true),
                  child: Text(
                    widget.mode == FunetSmartInputMode.search
                        ? 'Rechercher'
                        : 'Envoyer',
                  ),
                ),
              ] else ...[
                OutlinedButton(
                  onPressed: _cancel,
                  child: const Text('Fermer'),
                ),
                if (_phase != _VoicePhase.error)
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        _finalText = '';
                        _partial = '';
                        _seconds = 0;
                      });
                      _listen();
                    },
                    child: const Text('Réessayer'),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

enum _VoicePhase { listening, preview, empty, error }
