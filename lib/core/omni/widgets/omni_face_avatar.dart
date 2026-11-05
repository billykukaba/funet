import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/omni/omni_speech_clock.dart';
import 'package:funet/core/theme/funet_colors.dart';

/// Visemes shared with OMNI Core's living face. Letters come from the text,
/// never from a random mouth cycle.
/// Mouth marks for the yellow emoji. A waveform list, when present, wins over the text.
List<String> omniMouthMarks(
  String text, {
  List<String>? waveformVisemes,
  bool speaking = true,
}) {
  if (!speaking) return const [];
  if (waveformVisemes != null) return waveformVisemes;
  return omniVisemes(text);
}

List<String> omniVisemes(String text, {bool laugh = false}) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return const [];
  const vowels = {'a': 'A', 'e': 'E', 'i': 'I', 'o': 'O', 'u': 'U', 'y': 'I'};
  const consonants = {
    'b': 'M', 'm': 'M', 'p': 'M',
    'f': 'F', 'v': 'F',
    'l': 'L',
    'c': 'S', 's': 'S', 'z': 'S',
    'd': 'T', 'n': 'T', 't': 'T',
    'r': 'R',
    'g': 'K', 'k': 'K', 'q': 'K',
    'j': 'J', 'w': 'U',
  };
  final marks = <String>['rest'];
  for (final char in trimmed.toLowerCase().split('')) {
    final vowel = vowels[char];
    if (vowel != null) {
      marks.add(laugh && (vowel == 'A' || vowel == 'E' || vowel == 'O') ? 'rire' : vowel);
    } else if (consonants.containsKey(char)) {
      marks.add(consonants[char]!);
    } else if (',.;!?'.contains(char)) {
      marks.add('rest');
    }
  }
  marks.add('rest');
  return marks;
}

/// Yellow living emoji face of OMNI. No human body. The widget displays a
/// state; it does not decide a mission.
class OmniFaceAvatar extends StatefulWidget {
  const OmniFaceAvatar({
    super.key,
    this.size = 56,
    this.active = false,
    this.showLabels = true,
    this.listening = false,
    this.thinking = false,
    this.speaking = false,
    this.confirming = false,
    this.speechText = '',
    this.waveformVisemes,
    this.speechClock,
    this.callState = '',
    this.expression,
    this.quality = 'medium',
  });

  final double size;
  final bool active;
  final bool showLabels;
  final bool listening;
  final bool thinking;
  final bool speaking;
  final bool confirming;
  final String speechText;
  final List<String>? waveformVisemes;
  final OmniSpeechClock? speechClock;
  final String callState;
  final String? expression;
  final String quality;

  @override
  State<OmniFaceAvatar> createState() => _OmniFaceAvatarState();
}

class _OmniFaceAvatarState extends State<OmniFaceAvatar> with TickerProviderStateMixin {
  late final AnimationController _life;
  late final AnimationController _speech;
  late Listenable _scene;

  @override
  void initState() {
    super.initState();
    _life = AnimationController(vsync: this, duration: const Duration(milliseconds: 4800));
    _speech = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _bindScene();
    if (widget.quality != 'minimal' && widget.callState != 'offline') _life.repeat();
    _syncSpeech();
  }

  @override
  void didUpdateWidget(OmniFaceAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.speechClock != widget.speechClock) _bindScene();
    if (widget.quality == 'minimal' || widget.callState == 'offline') {
      _life.stop();
    } else if (!_life.isAnimating) {
      _life.repeat();
    }
    _syncSpeech();
  }

  void _bindScene() {
    _scene = Listenable.merge([
      _life,
      widget.speechClock ?? _speech,
    ]);
  }

  bool get _clockOwnsMouth {
    final clock = widget.speechClock;
    if (clock == null || !clock.holdsMouth) return false;
    final playbackOver = clock.finished || clock.interrupted;
    if (playbackOver && widget.speaking && widget.callState != 'speaking') {
      return false;
    }
    return true;
  }

  void _syncSpeech() {
    if (_clockOwnsMouth) {
      _speech.stop();
      _speech.value = 0;
      return;
    }
    final marks = omniMouthMarks(
      widget.speechText,
      waveformVisemes: widget.waveformVisemes,
      speaking: widget.speaking,
    );
    if (marks.isEmpty || widget.quality == 'minimal') {
      _speech.stop();
      _speech.value = 0;
      return;
    }
    _speech.duration = Duration(milliseconds: math.max(280, marks.length * 70));
    if (!_speech.isAnimating) _speech.repeat();
  }

  String get _expression {
    if (widget.confirming) return 'attentif';
    switch (widget.callState) {
      case 'listening':
        return 'regard_attentif';
      case 'thinking':
        return 'regard_concentre';
      case 'speaking':
        return 'sourire_naturel';
      case 'interrupted':
      case 'error':
      case 'offline':
      case 'idle':
        return 'sourire_paisible';
    }
    final named = widget.expression;
    if (named != null && named.isNotEmpty) return named;
    if (widget.listening && !widget.speaking) return 'regard_attentif';
    if (widget.thinking) return 'regard_concentre';
    if (widget.speaking) return 'sourire_naturel';
    return 'sourire_paisible';
  }

  String get _viseme {
    final clock = widget.speechClock;
    if (clock != null && _clockOwnsMouth) {
      return (clock.finished || clock.interrupted) ? '' : clock.viseme;
    }
    final marks = omniMouthMarks(
      widget.speechText,
      waveformVisemes: widget.waveformVisemes,
      speaking: widget.speaking,
    );
    if (marks.isEmpty) return '';
    final index = (_speech.value * marks.length).floor().clamp(0, marks.length - 1);
    return marks[index];
  }

  @override
  void dispose() {
    _life.dispose();
    _speech.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final face = AnimatedBuilder(
      animation: _scene,
      builder: (context, _) {
        final breath = widget.quality == 'minimal' || widget.callState == 'offline'
            ? 0.0
            : math.sin(_life.value * math.pi * 2);
        final blink = widget.quality != 'minimal' &&
            widget.callState != 'offline' &&
            _life.value > 0.94;
        return Semantics(
          label: widget.callState.isEmpty
              ? 'Visage OMNI $_expression'
              : 'Visage OMNI ${widget.callState} $_expression',
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                center: Alignment(-0.35, -0.4),
                radius: 0.95,
                colors: [Color(0xFFFFF4B8), Color(0xFFFFD54F), Color(0xFFF0A202)],
              ),
              border: Border.all(
                color: widget.active ? const Color(0xFFFFE082) : const Color(0xFFE6A100),
                width: widget.active ? 2.2 : 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x66F0A202),
                  blurRadius: widget.active ? 16 : 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: CustomPaint(
              painter: _OmniEmojiPainter(
                expression: _expression,
                viseme: _viseme,
                breath: breath,
                blink: blink,
                alive: widget.quality != 'minimal',
              ),
            ),
          ),
        );
      },
    );

    if (!widget.showLabels) return face;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        face,
        const SizedBox(height: 6),
        Text(
          'IA',
          style: TextStyle(
            color: FunetColors.favoriteGold.withValues(alpha: 0.9),
            fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'OMNI',
          style: TextStyle(
            color: widget.active ? FunetColors.favoriteGold : Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
          ),
        ),
      ],
    );
  }
}

class _OmniEmojiPainter extends CustomPainter {
  _OmniEmojiPainter({
    required this.expression,
    required this.viseme,
    required this.breath,
    required this.blink,
    required this.alive,
  });

  final String expression;
  final String viseme;
  final double breath;
  final bool blink;
  final bool alive;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + breath * size.height * 0.012);
    final tilt = expression == 'regard_interrogatif' || expression == 'perplexe' ? 0.08 : breath * 0.03;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(alive ? tilt : 0);
    canvas.translate(-center.dx, -center.dy);

    final gaze = alive ? breath * size.width * 0.015 : 0.0;
    final lookUp = expression == 'regard_attentif' || expression == 'yeux_haut' ? -size.height * 0.02 : 0.0;
    final eyeOpen = blink ? 0.08 : (expression == 'emerveillement' || expression == 'yeux_ouverts' ? 1.15 : 1.0);
    final smile = expression.contains('sourire') || expression == 'bonheur' || expression == 'enthousiasme' || expression == 'satisfaction';
    final sad = expression.contains('triste') || expression == 'larmes' || expression == 'regard_compatissant';
    final wink = expression == 'clin_oeil';
    final cheek = smile || expression.contains('rire');

    final eye = Paint()..color = const Color(0xFF2A2118);
    final brow = Paint()
      ..color = const Color(0xFF6A4A12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.035
      ..strokeCap = StrokeCap.round;
    final mouth = Paint()
      ..color = const Color(0xFF5C3B10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.045
      ..strokeCap = StrokeCap.round;

    if (cheek) {
      final blush = Paint()..color = const Color(0x33E07A3D);
      canvas.drawCircle(center + Offset(-size.width * 0.24, size.height * 0.08), size.width * 0.07, blush);
      canvas.drawCircle(center + Offset(size.width * 0.24, size.height * 0.08), size.width * 0.07, blush);
    }

    final left = center + Offset(-size.width * 0.16 + gaze, -size.height * 0.08 + lookUp);
    final right = center + Offset(size.width * 0.16 + gaze, -size.height * 0.08 + lookUp);
    _eye(canvas, left, size, eyeOpen * (wink ? 0.08 : 1), eye);
    _eye(canvas, right, size, eyeOpen, eye);
    _brow(canvas, left, size, brow, raised: expression == 'regard_interrogatif' || expression == 'emerveillement');
    _brow(canvas, right, size, brow, raised: expression == 'emerveillement', down: expression == 'regard_concentre' || expression == 'professionnel');
    _mouth(canvas, center, size, mouth, sad: sad, smile: smile, viseme: viseme);
    canvas.restore();
  }

  void _eye(Canvas canvas, Offset at, Size size, double open, Paint paint) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(1, open.clamp(0.08, 1.2));
    canvas.drawCircle(Offset.zero, size.width * 0.055, paint);
    canvas.restore();
  }

  void _brow(Canvas canvas, Offset eye, Size size, Paint paint, {bool raised = false, bool down = false}) {
    final lift = raised ? -size.height * 0.045 : down ? size.height * 0.01 : -size.height * 0.02;
    final y = eye.dy - size.height * 0.07 + lift;
    canvas.drawLine(Offset(eye.dx - size.width * 0.06, y), Offset(eye.dx + size.width * 0.06, y + (down ? size.height * 0.015 : 0)), paint);
  }

  void _mouth(Canvas canvas, Offset center, Size size, Paint paint, {required bool sad, required bool smile, required String viseme}) {
    final at = center + Offset(0, size.height * 0.16);
    final width = size.width * (viseme == 'E' || viseme == 'rire' ? 0.34 : 0.26);
    final height = switch (viseme) {
      'rest' || 'M' || '' => smile ? size.height * 0.08 : size.height * 0.03,
      'A' || 'O' || 'rire' => size.height * 0.16,
      'U' || 'F' => size.height * 0.07,
      _ => size.height * 0.09,
    };
    final rect = Rect.fromCenter(center: at, width: width, height: height);
    if (viseme == 'A' || viseme == 'O' || viseme == 'rire' || viseme == 'U') {
      canvas.drawOval(rect, paint..style = PaintingStyle.stroke);
      return;
    }
    final path = Path();
    if (sad && viseme.isEmpty) {
      path.moveTo(at.dx - width / 2, at.dy + height);
      path.quadraticBezierTo(at.dx, at.dy - height, at.dx + width / 2, at.dy + height);
    } else {
      path.moveTo(at.dx - width / 2, at.dy);
      path.quadraticBezierTo(at.dx, at.dy + (smile || viseme == 'E' ? height : height * 0.3), at.dx + width / 2, at.dy);
    }
    canvas.drawPath(path, paint..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(covariant _OmniEmojiPainter oldDelegate) {
    return oldDelegate.expression != expression ||
        oldDelegate.viseme != viseme ||
        oldDelegate.breath != breath ||
        oldDelegate.blink != blink ||
        oldDelegate.alive != alive;
  }
}
