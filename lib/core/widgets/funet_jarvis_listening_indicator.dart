import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/voice/background_voice_service.dart';

/// Indicateur discret « JARVIS écoute » — overlay non bloquant.
class FunetJarvisListeningIndicator extends StatelessWidget {
  const FunetJarvisListeningIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: BackgroundVoiceService.instance.voiceState,
      builder: (context, _) {
        final vs = BackgroundVoiceService.instance.voiceState;
        final active = BackgroundVoiceService.instance.isSessionActive &&
            (vs.isJarvisListening || vs.isJarvisProcessing);
        if (!active) return const SizedBox.shrink();

        return IgnorePointer(
          child: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _ListeningPill(
                  processing: vs.isJarvisProcessing,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ListeningPill extends StatefulWidget {
  const _ListeningPill({required this.processing});

  final bool processing;

  @override
  State<_ListeningPill> createState() => _ListeningPillState();
}

class _ListeningPillState extends State<_ListeningPill>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  var _started = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
      value: 1,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (FunetMotion.reduce(context)) {
      _c.value = 1;
    } else {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.72, end: 1).animate(
        CurvedAnimation(parent: _c, curve: Curves.easeInOut),
      ),
      child: Material(
        color: Colors.black.withOpacity(0.42),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PulseDot(controller: _c, accent: FunetColorRoles.brandAccent),
              const SizedBox(width: 8),
              Text(
                widget.processing ? 'JARVIS réfléchit…' : 'JARVIS écoute',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulseDot extends StatelessWidget {
  const _PulseDot({required this.controller, required this.accent});

  final AnimationController controller;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = controller.value;
        return Container(
          width: 8 + t * 2,
          height: 8 + t * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accent,
            boxShadow: [
              BoxShadow(
                color: accent.withOpacity(0.35 + t * 0.35),
                blurRadius: 6 + t * 4,
              ),
            ],
          ),
        );
      },
    );
  }
}
