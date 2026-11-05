import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/voice/background_voice_service.dart';
import 'package:funet/core/voice/omni_voice_session_phase.dart';
import 'package:funet/core/voice/omni_voice_state.dart';
import 'package:funet/core/widgets/funet_loader.dart';

/// Siri-style animated Omni mic — idle icon or pulsing rings when active.
class OmniSiriMicButton extends StatefulWidget {
  const OmniSiriMicButton({
    super.key,
    this.heroTag = 'omni_siri_mic',
    this.compact = false,
  });

  final String heroTag;
  final bool compact;

  @override
  State<OmniSiriMicButton> createState() => _OmniSiriMicButtonState();
}

enum _OmniMicVisual { idle, listening, processing, speaking }

class _OmniSiriMicButtonState extends State<OmniSiriMicButton>
    with TickerProviderStateMixin {
  late final AnimationController _rippleController;
  late final AnimationController _speakController;
  late final OmniVoiceState _voiceState;
  _OmniMicVisual _visual = _OmniMicVisual.idle;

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

  _OmniMicVisual _visualFor(OmniVoiceState voiceState) {
    if (voiceState.isOmniSpeaking) return _OmniMicVisual.speaking;
    if (voiceState.isOmniProcessing) return _OmniMicVisual.processing;
    if (voiceState.userPausedListening) return _OmniMicVisual.idle;
    if (voiceState.isOmniListening ||
        voiceState.sessionPhase == OmniVoiceSessionPhase.restarting) {
      return _OmniMicVisual.listening;
    }
    return _OmniMicVisual.idle;
  }

  void _syncAnimations(_OmniMicVisual visual) {
    if (visual == _OmniMicVisual.idle) {
      _rippleController.stop();
      _speakController.stop();
      return;
    }
    if (visual == _OmniMicVisual.speaking) {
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
    final active = _visual != _OmniMicVisual.idle;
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

  String _tooltipFor(_OmniMicVisual visual) {
    switch (visual) {
      case _OmniMicVisual.idle:
        return 'Parler à Omni';
      case _OmniMicVisual.listening:
        return 'Omni écoute';
      case _OmniMicVisual.processing:
        return 'Omni réfléchit';
      case _OmniMicVisual.speaking:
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

  final _OmniMicVisual visual;
  final AnimationController ripple;
  final AnimationController speak;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final coreColor = switch (visual) {
      _OmniMicVisual.listening => const Color(0xFF3B82F6),
      _OmniMicVisual.processing => FunetColors.gold,
      _OmniMicVisual.speaking => FunetColors.goldSoft,
      _OmniMicVisual.idle => FunetColors.gold,
    };

    return AnimatedBuilder(
      animation: Listenable.merge([ripple, speak]),
      builder: (context, child) {
        return CustomPaint(
          painter: _SiriRipplePainter(
            progress: visual == _OmniMicVisual.speaking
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
          child: visual == _OmniMicVisual.processing
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: FunetLoader.compact(color: Colors.black87),
                )
              : FunetIcon(
                  visual == _OmniMicVisual.speaking
                      ? FunetSymbols.volumeUp
                      : FunetSymbols.graphicEq,
                  filled: visual == _OmniMicVisual.listening,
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
  final _OmniMicVisual mode;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ringCount = mode == _OmniMicVisual.speaking ? 2 : 3;
    final maxExpand = compact ? 22.0 : 30.0;
    final baseRadius = compact ? 18.0 : 22.0;

    for (var i = 0; i < ringCount; i++) {
      final phase = (progress + i / ringCount) % 1.0;
      final radius = baseRadius + phase * maxExpand;
      final opacity =
          (1 - phase) * (mode == _OmniMicVisual.speaking ? 0.55 : 0.42);
      final stroke = mode == _OmniMicVisual.processing ? 2.4 : 2.0;

      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = color.withOpacity(opacity.clamp(0.0, 1.0))
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
    }

    if (mode == _OmniMicVisual.listening) {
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
