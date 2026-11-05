import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/voice/background_voice_service.dart';
import 'package:funet/core/voice/omni_voice_session_phase.dart';
import 'package:funet/core/voice/omni_voice_state.dart';
import 'package:funet/core/widgets/funet_loader.dart';

/// Siri-style animated mic on Home — observes [BackgroundVoiceService]
/// ([OmniVoiceState]). Kept as [JarvisSiriMicButton] for existing Home call sites.
class JarvisSiriMicButton extends StatefulWidget {
  const JarvisSiriMicButton({
    super.key,
    this.heroTag = 'jarvis_siri_mic',
    this.compact = false,
  });

  final String heroTag;
  final bool compact;

  @override
  State<JarvisSiriMicButton> createState() => _JarvisSiriMicButtonState();
}

enum _JarvisMicVisual { idle, listening, processing, speaking }

class _JarvisSiriMicButtonState extends State<JarvisSiriMicButton>
    with TickerProviderStateMixin {
  late final AnimationController _rippleController;
  late final AnimationController _speakController;
  late final OmniVoiceState _voiceState;
  _JarvisMicVisual _visual = _JarvisMicVisual.idle;

  @override
  void initState() {
    super.initState();
    _voiceState = BackgroundVoiceService.instance.voiceState;
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _speakController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _voiceState.addListener(_onVoiceStateChanged);
    _visual = _visualFor(_voiceState);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncAnimations(_visual);
    });
  }

  @override
  void dispose() {
    _voiceState.removeListener(_onVoiceStateChanged);
    _rippleController.dispose();
    _speakController.dispose();
    super.dispose();
  }

  void _onVoiceStateChanged() {
    if (!mounted) return;
    final next = _visualFor(_voiceState);
    if (next == _visual) return;
    setState(() => _visual = next);
    _syncAnimations(next);
  }

  _JarvisMicVisual _visualFor(OmniVoiceState voiceState) {
    if (voiceState.isOmniSpeaking) return _JarvisMicVisual.speaking;
    if (voiceState.isOmniProcessing) return _JarvisMicVisual.processing;
    if (voiceState.userPausedListening) return _JarvisMicVisual.idle;
    if (voiceState.isOmniListening ||
        voiceState.sessionPhase == OmniVoiceSessionPhase.restarting) {
      return _JarvisMicVisual.listening;
    }
    return _JarvisMicVisual.idle;
  }

  void _syncAnimations(_JarvisMicVisual visual) {
    if (visual == _JarvisMicVisual.idle) {
      _rippleController.stop();
      _speakController.stop();
      return;
    }
    if (visual == _JarvisMicVisual.speaking) {
      if (!_speakController.isAnimating) {
        _speakController.repeat(reverse: true);
      }
      _rippleController.stop();
      return;
    }
    if (!_rippleController.isAnimating) {
      _rippleController.repeat();
    }
    _speakController.stop();
  }

  void _onPressed(BuildContext context) {
    BackgroundVoiceService.instance.startVoiceCommand(context);
  }

  @override
  Widget build(BuildContext context) {
    final active = _visual != _JarvisMicVisual.idle;
    final size = widget.compact ? 48.0 : 76.0;

    return Semantics(
      button: true,
      label: _tooltipFor(_visual),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onPressed(context),
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: size,
            height: size,
            child: active
                ? _SiriActiveMic(
                    visual: _visual,
                    ripple: _rippleController,
                    speak: _speakController,
                    compact: widget.compact,
                  )
                : _IdleMic(compact: widget.compact),
          ),
        ),
      ),
    );
  }

  String _tooltipFor(_JarvisMicVisual visual) {
    switch (visual) {
      case _JarvisMicVisual.idle:
        return 'Parler à Omni';
      case _JarvisMicVisual.listening:
        return 'Omni écoute';
      case _JarvisMicVisual.processing:
        return 'Omni réfléchit';
      case _JarvisMicVisual.speaking:
        return 'Omni parle';
    }
  }
}

class _IdleMic extends StatelessWidget {
  const _IdleMic({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FloatingActionButton.small(
        heroTag: null,
        onPressed: null,
        elevation: 4,
        backgroundColor: Colors.black.withOpacity(0.72),
        child: FunetIcon(
          FunetSymbols.micNone,
          color: FunetColors.gold,
          size: compact ? 22 : 26,
        ),
      ),
    );
  }
}

class _SiriActiveMic extends StatelessWidget {
  const _SiriActiveMic({
    required this.visual,
    required this.ripple,
    required this.speak,
    required this.compact,
  });

  final _JarvisMicVisual visual;
  final AnimationController ripple;
  final AnimationController speak;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final coreColor = switch (visual) {
      _JarvisMicVisual.listening => const Color(0xFF3B82F6),
      _JarvisMicVisual.processing => FunetColors.gold,
      _JarvisMicVisual.speaking => FunetColors.goldSoft,
      _JarvisMicVisual.idle => FunetColors.gold,
    };

    return AnimatedBuilder(
      animation: Listenable.merge([ripple, speak]),
      builder: (context, child) {
        return CustomPaint(
          painter: _SiriRipplePainter(
            progress: visual == _JarvisMicVisual.speaking
                ? speak.value
                : ripple.value,
            color: coreColor,
            mode: visual,
            compact: compact,
          ),
          child: child,
        );
      },
      child: Center(
        child: Container(
          width: compact ? 36 : 44,
          height: compact ? 36 : 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: coreColor.withOpacity(0.92),
            boxShadow: [
              BoxShadow(
                color: coreColor.withOpacity(0.45),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ],
          ),
          child: visual == _JarvisMicVisual.processing
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: FunetLoader.compact(color: Colors.black87),
                )
              : FunetIcon(
                  visual == _JarvisMicVisual.speaking
                      ? FunetSymbols.volumeUp
                      : FunetSymbols.graphicEq,
                  filled: visual == _JarvisMicVisual.listening,
                  color: Colors.white,
                  size: compact ? 20 : 24,
                ),
        ),
      ),
    );
  }
}

class _SiriRipplePainter extends CustomPainter {
  _SiriRipplePainter({
    required this.progress,
    required this.color,
    required this.mode,
    required this.compact,
  });

  final double progress;
  final Color color;
  final _JarvisMicVisual mode;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ringCount = mode == _JarvisMicVisual.speaking ? 2 : 3;
    final maxExpand = compact ? 22.0 : 30.0;
    final baseRadius = compact ? 18.0 : 22.0;

    for (var i = 0; i < ringCount; i++) {
      final phase = (progress + i / ringCount) % 1.0;
      final radius = baseRadius + phase * maxExpand;
      final opacity =
          (1 - phase) * (mode == _JarvisMicVisual.speaking ? 0.55 : 0.42);
      final stroke = mode == _JarvisMicVisual.processing ? 2.4 : 2.0;

      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = color.withOpacity(opacity.clamp(0.0, 1.0))
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    }

    if (mode == _JarvisMicVisual.listening) {
      final wavePhase = progress * math.pi * 2;
      for (var bar = 0; bar < 5; bar++) {
        final x = center.dx - 14 + bar * 7.0;
        final h = 4 + math.sin(wavePhase + bar * 0.8).abs() * 8;
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(x, center.dy + 26), width: 3, height: h),
          const Radius.circular(2),
        );
        canvas.drawRRect(
          rect,
          Paint()..color = color.withOpacity(0.55),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SiriRipplePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.mode != mode;
  }
}
