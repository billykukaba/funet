import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_messaging_tokens.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_semantic_icon_colors.dart';
import 'package:funet/core/widgets/funet_send_button.dart';

/// Studio d’enregistrement vocal premium — identité messagerie FUNET.
class FunetVoiceRecordBar extends StatefulWidget {
  const FunetVoiceRecordBar({
    super.key,
    required this.onCancel,
    required this.onSend,
    this.onPauseChanged,
  });

  final VoidCallback onCancel;
  final VoidCallback onSend;
  final ValueChanged<bool>? onPauseChanged;

  @override
  State<FunetVoiceRecordBar> createState() => _FunetVoiceRecordBarState();
}

class _FunetVoiceRecordBarState extends State<FunetVoiceRecordBar>
    with TickerProviderStateMixin {
  late final AnimationController _pulse;
  late final AnimationController _wave;
  late final AnimationController _enter;
  var _paused = false;
  var _seconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: FunetMotion.medium,
    )..forward();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _wave = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_paused && mounted) setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _enter.dispose();
    _pulse.dispose();
    _wave.dispose();
    super.dispose();
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    widget.onPauseChanged?.call(_paused);
    if (_paused) {
      _pulse.stop();
      _wave.stop();
    } else {
      _pulse.repeat(reverse: true);
      _wave.repeat();
    }
  }

  String get _label {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return FadeTransition(
      opacity: CurvedAnimation(parent: _enter, curve: FunetMotion.enterCurve),
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.12),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: _enter, curve: FunetMotion.enterCurve),
        ),
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: EdgeInsets.fromLTRB(
              14,
              14,
              14,
              12 + bottomInset.clamp(6.0, 28.0),
            ),
            decoration: BoxDecoration(
              color: FunetMessagingTokens.composerDockFill,
              boxShadow: FunetMessagingTokens.composerShadow,
              border: Border(
                top: BorderSide(
                  color: FunetSemanticIconColors.recording.withOpacity(0.28),
                  width: 1.2,
                ),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white.withOpacity(0.07)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        FunetSemanticIconColors.recording.withOpacity(0.10),
                        Colors.white.withOpacity(0.03),
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _paused ? 'En pause' : 'Enregistrement en cours',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            letterSpacing: 0.4,
                            color: FunetColorRoles.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 14),
                        AnimatedBuilder(
                          animation: _pulse,
                          builder: (context, child) {
                            final t = reduce ? 1.0 : _pulse.value;
                            return Container(
                              width: 72,
                              height: 72,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: FunetSemanticIconColors.recording
                                    .withOpacity(0.14 + t * 0.14),
                                border: Border.all(
                                  color: FunetSemanticIconColors.recording
                                      .withOpacity(0.5 + t * 0.4),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: FunetSemanticIconColors.recording
                                        .withOpacity(0.22 + t * 0.3),
                                    blurRadius: 18 + t * 14,
                                    spreadRadius: t * 2,
                                  ),
                                ],
                              ),
                              child: child,
                            );
                          },
                          child: FunetIcon(
                            _paused ? FunetSymbols.micOff : FunetSymbols.mic,
                            color: FunetSemanticIconColors.recording,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 36,
                          width: double.infinity,
                          child: AnimatedBuilder(
                            animation: _wave,
                            builder: (context, _) {
                              return CustomPaint(
                                painter: _StudioWavePainter(
                                  progress: _paused ? 0.12 : _wave.value,
                                  active: !_paused,
                                  color: FunetSemanticIconColors.recording,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _label,
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 2,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            color: FunetColorRoles.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            _RoundAction(
                              tooltip: 'Annuler',
                              onPressed: widget.onCancel,
                              color: FunetSemanticIconColors.delete
                                  .withOpacity(0.18),
                              icon: FunetIcon(
                                FunetSymbols.close,
                                color: FunetSemanticIconColors.delete,
                              ),
                            ),
                            const SizedBox(width: 10),
                            _RoundAction(
                              tooltip: _paused ? 'Reprendre' : 'Pause',
                              onPressed: _togglePause,
                              color: Colors.white.withOpacity(0.08),
                              icon: FunetIcon(
                                _paused
                                    ? FunetSymbols.playArrow
                                    : FunetSymbols.pause,
                                color: FunetColorRoles.neutralIcon,
                              ),
                            ),
                            const Spacer(),
                            FunetSendButton(
                              size: 48,
                              onPressed: widget.onSend,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.tooltip,
    required this.onPressed,
    required this.color,
    required this.icon,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final Color color;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 46,
            height: 46,
            child: Center(child: icon),
          ),
        ),
      ),
    );
  }
}

class _StudioWavePainter extends CustomPainter {
  _StudioWavePainter({
    required this.progress,
    required this.active,
    required this.color,
  });

  final double progress;
  final bool active;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(active ? 0.92 : 0.32)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    const bars = 28;
    final gap = size.width / bars;
    for (var i = 0; i < bars; i++) {
      final phase = (progress * math.pi * 2) + i * 0.38;
      final amp = active
          ? (0.18 + 0.82 * ((math.sin(phase) + 1) / 2))
          : 0.15 + (i % 4) * 0.06;
      final centerBoost = 1 - ((i - bars / 2).abs() / (bars / 2)) * 0.35;
      final h = size.height * amp * centerBoost;
      final x = gap * i + gap / 2;
      canvas.drawLine(
        Offset(x, (size.height - h) / 2),
        Offset(x, (size.height + h) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StudioWavePainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.active != active;
}
