import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:funet/core/jarvis/jarvis_orb_position_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/voice/background_voice_service.dart';
import 'package:funet/core/voice/jarvis_voice_session_phase.dart';
import 'package:funet/core/voice/jarvis_voice_state.dart';

/// États visuels de l’orb JARVIS (miroir du pipeline vocal réel).
enum JarvisOrbVisualState {
  inactive,
  listening,
  processing,
  speaking,
  error,
}

/// Icône JARVIS flottante — assets officiels + animation liquide autour.
///
/// Tap = ON/OFF écoute continue. Drag = repositionnement (écoute non coupée).
class JarvisFloatingOrb extends StatefulWidget {
  const JarvisFloatingOrb({super.key});

  static const inactiveAsset = 'assets/branding/jarvis_icon_inactive.png';
  static const listeningAsset = 'assets/branding/jarvis_icon_listening.png';

  @override
  State<JarvisFloatingOrb> createState() => _JarvisFloatingOrbState();
}

class _JarvisFloatingOrbState extends State<JarvisFloatingOrb>
    with TickerProviderStateMixin {
  static const _orbLogicalSize = Size(96, 96);
  static const _dragSlop = 10.0;

  late final JarvisVoiceState _voiceState;
  late final AnimationController _liquid;
  late final AnimationController _awaken;
  late final AnimationController _errorFlash;

  JarvisOrbVisualState _visual = JarvisOrbVisualState.inactive;
  Offset? _position;
  Offset? _panStartGlobal;
  Offset? _posAtPanStart;
  bool _dragging = false;
  bool _layoutReady = false;

  @override
  void initState() {
    super.initState();
    _voiceState = BackgroundVoiceService.instance.voiceState;
    _liquid = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
    _awaken = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _errorFlash = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _voiceState.addListener(_onVoiceChanged);
    _visual = _mapVisual(_voiceState);
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncMotion(_visual);
      if (_visual != JarvisOrbVisualState.inactive) {
        _awaken.value = 1;
      }
    });
  }

  @override
  void dispose() {
    _voiceState.removeListener(_onVoiceChanged);
    _liquid.dispose();
    _awaken.dispose();
    _errorFlash.dispose();
    super.dispose();
  }

  void _onVoiceChanged() {
    if (!mounted) return;
    final next = _mapVisual(_voiceState);
    if (next == _visual) return;
    final wasInactive = _visual == JarvisOrbVisualState.inactive;
    setState(() => _visual = next);
    _syncMotion(next);
    if (wasInactive && next != JarvisOrbVisualState.inactive) {
      _awaken.forward(from: 0);
    } else if (next == JarvisOrbVisualState.inactive) {
      _awaken.reverse();
    }
    if (next == JarvisOrbVisualState.error) {
      _errorFlash.forward(from: 0);
    }
  }

  JarvisOrbVisualState _mapVisual(JarvisVoiceState vs) {
    final sessionOn = BackgroundVoiceService.instance.isSessionActive;
    if (!sessionOn || vs.userPausedListening) {
      return JarvisOrbVisualState.inactive;
    }
    if (vs.isJarvisSpeaking ||
        vs.sessionPhase == JarvisVoiceSessionPhase.speaking) {
      return JarvisOrbVisualState.speaking;
    }
    if (vs.isJarvisProcessing ||
        vs.sessionPhase == JarvisVoiceSessionPhase.processing) {
      return JarvisOrbVisualState.processing;
    }
    if (!vs.isJarvisMicReady && sessionOn) {
      return JarvisOrbVisualState.error;
    }
    if (vs.isJarvisListening ||
        vs.sessionPhase == JarvisVoiceSessionPhase.listening ||
        vs.sessionPhase == JarvisVoiceSessionPhase.restarting) {
      return JarvisOrbVisualState.listening;
    }
    // Session active but loop between utterances — still “listening mode”.
    return JarvisOrbVisualState.listening;
  }

  void _syncMotion(JarvisOrbVisualState visual) {
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduce || visual == JarvisOrbVisualState.inactive) {
      _liquid.stop();
      return;
    }
    final duration = switch (visual) {
      JarvisOrbVisualState.processing => const Duration(milliseconds: 2200),
      JarvisOrbVisualState.speaking => const Duration(milliseconds: 1600),
      JarvisOrbVisualState.error => const Duration(milliseconds: 2800),
      _ => const Duration(milliseconds: 4200),
    };
    if (_liquid.duration != duration) {
      _liquid.duration = duration;
    }
    if (!_liquid.isAnimating) {
      _liquid.repeat();
    }
  }

  void _ensurePosition(Size screen, EdgeInsets padding) {
    if (_layoutReady && _position != null) return;
    final stored = JarvisOrbPositionStore.offset;
    final desired = stored ??
        Offset(
          screen.width - padding.right - _orbLogicalSize.width - 16,
          screen.height - padding.bottom - _orbLogicalSize.height - 96,
        );
    _position = JarvisOrbPositionStore.clampToSafeArea(
      screen: screen,
      padding: padding,
      orbSize: _orbLogicalSize,
      desired: desired,
    );
    _layoutReady = true;
  }

  void _onPanStart(DragStartDetails details) {
    _dragging = false;
    _panStartGlobal = details.globalPosition;
    _posAtPanStart = _position;
  }

  void _onPanUpdate(DragUpdateDetails details, Size screen, EdgeInsets padding) {
    final start = _panStartGlobal;
    final origin = _posAtPanStart;
    if (start == null || origin == null) return;
    final delta = details.globalPosition - start;
    if (!_dragging && delta.distance > _dragSlop) {
      _dragging = true;
    }
    if (!_dragging) return;
    setState(() {
      _position = JarvisOrbPositionStore.clampToSafeArea(
        screen: screen,
        padding: padding,
        orbSize: _orbLogicalSize,
        desired: origin + delta,
      );
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_dragging && _position != null) {
      JarvisOrbPositionStore.save(_position!);
    } else {
      BackgroundVoiceService.instance.startVoiceCommand(context);
    }
    _dragging = false;
    _panStartGlobal = null;
    _posAtPanStart = null;
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screen = media.size;
    final padding = media.padding;
    _ensurePosition(screen, padding);
    final pos = _position ?? Offset.zero;
    final reduce = media.disableAnimations;
    final active = _visual != JarvisOrbVisualState.inactive;

    return Positioned(
      left: pos.dx,
      top: pos.dy,
      width: _orbLogicalSize.width,
      height: _orbLogicalSize.height,
      child: Semantics(
        button: true,
        label: _semanticsLabel(_visual),
        child: Listener(
          behavior: HitTestBehavior.opaque,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: _onPanStart,
            onPanUpdate: (d) => _onPanUpdate(d, screen, padding),
            onPanEnd: _onPanEnd,
            child: AnimatedBuilder(
              animation: Listenable.merge([_liquid, _awaken, _errorFlash]),
              builder: (context, _) {
                return _JarvisOrbVisual(
                  visual: _visual,
                  liquid: reduce ? 0 : _liquid.value,
                  awaken: _awaken.value,
                  errorFlash: _errorFlash.value,
                  reduceMotion: reduce,
                  active: active,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  String _semanticsLabel(JarvisOrbVisualState visual) {
    return switch (visual) {
      JarvisOrbVisualState.inactive => 'Activer Jarvis',
      JarvisOrbVisualState.listening => 'Jarvis écoute — taper pour désactiver',
      JarvisOrbVisualState.processing => 'Jarvis traite ta commande',
      JarvisOrbVisualState.speaking => 'Jarvis parle',
      JarvisOrbVisualState.error => 'Jarvis — erreur micro',
    };
  }
}

class _JarvisOrbVisual extends StatelessWidget {
  const _JarvisOrbVisual({
    required this.visual,
    required this.liquid,
    required this.awaken,
    required this.errorFlash,
    required this.reduceMotion,
    required this.active,
  });

  final JarvisOrbVisualState visual;
  final double liquid;
  final double awaken;
  final double errorFlash;
  final bool reduceMotion;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final showListeningArt = visual != JarvisOrbVisualState.inactive;
    final breath = reduceMotion
        ? 1.0
        : 1.0 + 0.028 * math.sin(liquid * math.pi * 2);
    final speakPulse = visual == JarvisOrbVisualState.speaking && !reduceMotion
        ? 1.0 + 0.04 * math.sin(liquid * math.pi * 4)
        : 1.0;
    final processTighten =
        visual == JarvisOrbVisualState.processing && !reduceMotion
            ? 1.0 + 0.018 * math.sin(liquid * math.pi * 6)
            : 1.0;
    final scale = breath * speakPulse * processTighten;
    final floatY = reduceMotion || !active
        ? 0.0
        : math.sin(liquid * math.pi * 2) * 2.4;

    final haloOpacity = switch (visual) {
      JarvisOrbVisualState.inactive => 0.0,
      JarvisOrbVisualState.listening => 0.22 + 0.08 * math.sin(liquid * math.pi * 2),
      JarvisOrbVisualState.processing => 0.28 + 0.1 * math.sin(liquid * math.pi * 4),
      JarvisOrbVisualState.speaking => 0.34 + 0.12 * math.sin(liquid * math.pi * 3),
      JarvisOrbVisualState.error => 0.35,
    };

    final haloColor = visual == JarvisOrbVisualState.error
        ? FunetColorRoles.jarvisError
        : FunetColors.funetBlue;

    return Transform.translate(
      offset: Offset(0, floatY),
      child: Transform.scale(
        scale: scale,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (active && !reduceMotion)
              CustomPaint(
                size: const Size(96, 96),
                painter: _LiquidHaloPainter(
                  progress: liquid,
                  color: haloColor,
                  intensity: haloOpacity.clamp(0.0, 0.5),
                  mode: visual,
                ),
              ),
            // Soft depth glow (cheap, no BackdropFilter on Web).
            if (active)
              IgnorePointer(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: haloColor.withOpacity(
                          (haloOpacity * 0.85).clamp(0.0, 0.45),
                        ),
                        blurRadius: visual == JarvisOrbVisualState.speaking
                            ? 22
                            : 16,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            // Crossfade inactive ↔ listening official assets.
            SizedBox(
              width: 88,
              height: 88,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: (1.0 - awaken).clamp(0.0, 1.0),
                    child: Image.asset(
                      JarvisFloatingOrb.inactiveAsset,
                      width: 64,
                      height: 64,
                      filterQuality: FilterQuality.high,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    ),
                  ),
                  Opacity(
                    opacity: awaken.clamp(0.0, 1.0),
                    child: Image.asset(
                      JarvisFloatingOrb.listeningAsset,
                      width: showListeningArt ? 88 : 64,
                      height: showListeningArt ? 88 : 64,
                      filterQuality: FilterQuality.high,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    ),
                  ),
                  if (visual == JarvisOrbVisualState.error)
                    Opacity(
                      opacity: (1 - errorFlash).clamp(0.15, 0.55),
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: FunetColorRoles.jarvisError.withOpacity(0.7),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ondulations liquides autour de l’icône — ne déforme pas le logo asset.
class _LiquidHaloPainter extends CustomPainter {
  _LiquidHaloPainter({
    required this.progress,
    required this.color,
    required this.intensity,
    required this.mode,
  });

  final double progress;
  final Color color;
  final double intensity;
  final JarvisOrbVisualState mode;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ringCount = mode == JarvisOrbVisualState.speaking ? 2 : 3;

    for (var i = 0; i < ringCount; i++) {
      final phase = (progress + i / ringCount) % 1.0;
      final base = 28.0 + i * 2.0;
      final expand = mode == JarvisOrbVisualState.processing ? 14.0 : 18.0;
      final radius = base + phase * expand;
      final opacity = (1 - phase) * intensity;
      final wobble = math.sin(progress * math.pi * 2 + i) * 1.2;

      final path = Path();
      const steps = 48;
      for (var s = 0; s <= steps; s++) {
        final t = s / steps;
        final angle = t * math.pi * 2;
        final r = radius +
            math.sin(angle * 3 + progress * math.pi * 2) * wobble +
            math.cos(angle * 5 - progress * math.pi * 2) * (wobble * 0.55);
        final p = Offset(
          center.dx + math.cos(angle) * r,
          center.dy + math.sin(angle) * r,
        );
        if (s == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();

      canvas.drawPath(
        path,
        Paint()
          ..color = color.withOpacity(opacity.clamp(0.0, 0.45))
          ..style = PaintingStyle.stroke
          ..strokeWidth = mode == JarvisOrbVisualState.processing ? 1.6 : 1.25
          ..isAntiAlias = true,
      );
    }

    // Soft horizontal liquid ribbon suggestion (listening only).
    if (mode == JarvisOrbVisualState.listening ||
        mode == JarvisOrbVisualState.speaking) {
      final paint = Paint()
        ..color = color.withOpacity((intensity * 0.35).clamp(0.0, 0.2))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..isAntiAlias = true;
      final wave = Path();
      final y = center.dy;
      wave.moveTo(4, y);
      for (var x = 4.0; x <= size.width - 4; x += 3) {
        final yy = y +
            math.sin((x / size.width) * math.pi * 2 + progress * math.pi * 2) *
                3.5;
        wave.lineTo(x, yy);
      }
      canvas.drawPath(wave, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LiquidHaloPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.intensity != intensity ||
        oldDelegate.mode != mode ||
        oldDelegate.color != color;
  }
}
