import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:funet/core/messaging/send_animation/funet_paper_plane_painter.dart';

/// Une course d’avion — Chat ou JARVIS (toute l’app).
class FunetSendFlight {
  FunetSendFlight({
    required this.id,
    required this.origin,
    required this.color,
    this.failed = false,
  });

  final String id;
  final Offset origin;
  final Color color;
  final bool failed;
}

/// Contrôleur global — une animation par envoi, jamais bloquant réseau.
class FunetGlobalSendAnimationController extends ChangeNotifier {
  FunetGlobalSendAnimationController._();
  static final instance = FunetGlobalSendAnimationController._();

  final List<FunetSendFlight> _flights = [];
  Offset? _registeredComposerOrigin;

  List<FunetSendFlight> get flights => List.unmodifiable(_flights);

  /// ConversationPage enregistre la position du bouton Envoyer.
  void registerComposerOrigin(Offset? globalOrigin) {
    _registeredComposerOrigin = globalOrigin;
  }

  Offset? get registeredComposerOrigin => _registeredComposerOrigin;

  /// Lance un vol. [origin] en coordonnées globales (écran).
  String play({
    Offset? origin,
    Color? color,
    Size? screenSize,
  }) {
    final id = 'flight-${DateTime.now().microsecondsSinceEpoch}';
    final resolved = origin ??
        _registeredComposerOrigin ??
        _defaultOrigin(screenSize);
    _flights.add(
      FunetSendFlight(
        id: id,
        origin: resolved,
        color: color ?? const Color(0xFF141414),
      ),
    );
    notifyListeners();
    return id;
  }

  /// Interrompt élégamment un vol (échec d’envoi).
  void markFailed(String? flightId) {
    if (flightId == null) return;
    final i = _flights.indexWhere((f) => f.id == flightId);
    if (i < 0) return;
    final old = _flights[i];
    _flights[i] = FunetSendFlight(
      id: old.id,
      origin: old.origin,
      color: old.color,
      failed: true,
    );
    notifyListeners();
  }

  void complete(String id) {
    _flights.removeWhere((f) => f.id == id);
    notifyListeners();
  }

  Offset _defaultOrigin(Size? screenSize) {
    final s = screenSize ?? const Size(390, 844);
    return Offset(s.width * 0.78, s.height * 0.88);
  }
}

/// Overlay app-wide — monté dans [RootPage], IgnorePointer.
class FunetGlobalSendAnimationOverlay extends StatefulWidget {
  const FunetGlobalSendAnimationOverlay({super.key});

  @override
  State<FunetGlobalSendAnimationOverlay> createState() =>
      _FunetGlobalSendAnimationOverlayState();
}

class _FunetGlobalSendAnimationOverlayState
    extends State<FunetGlobalSendAnimationOverlay> {
  @override
  void initState() {
    super.initState();
    FunetGlobalSendAnimationController.instance.addListener(_onCtrl);
  }

  void _onCtrl() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    FunetGlobalSendAnimationController.instance.removeListener(_onCtrl);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final flights = FunetGlobalSendAnimationController.instance.flights;
    if (flights.isEmpty) return const SizedBox.shrink();

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final f in flights)
            _FunetSendFlightLayer(
              key: ValueKey(f.id),
              flight: f,
              onDone: () =>
                  FunetGlobalSendAnimationController.instance.complete(f.id),
            ),
        ],
      ),
    );
  }
}

class _FunetSendFlightLayer extends StatefulWidget {
  const _FunetSendFlightLayer({
    super.key,
    required this.flight,
    required this.onDone,
  });

  final FunetSendFlight flight;
  final VoidCallback onDone;

  @override
  State<_FunetSendFlightLayer> createState() => _FunetSendFlightLayerState();
}

class _FunetSendFlightLayerState extends State<_FunetSendFlightLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  var _failing = false;

  static const _durationMs = 920;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _durationMs),
    );
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onDone();
    });
    _c.forward();
  }

  @override
  void didUpdateWidget(covariant _FunetSendFlightLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.flight.failed && !_failing) {
      _failing = true;
      // Raccourcit et inverse légèrement — échec discret.
      _c.animateTo(
        math.min(1.0, _c.value + 0.15),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final origin = widget.flight.origin;
    final brightness = Theme.of(context).brightness;
    final planeColor = brightness == Brightness.dark
        ? Color.lerp(widget.flight.color, Colors.white, 0.72)!
        : widget.flight.color;

    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = CurvedAnimation(
          parent: _c,
          curve: _failing
              ? Curves.easeOutCubic
              : const Cubic(0.22, 0.61, 0.18, 1.0),
        ).value;

        // Apparition : scale + opacity.
        final appear = Curves.easeOutCubic.transform((t / 0.18).clamp(0.0, 1.0));
        final fadeOut = t < 0.72
            ? 1.0
            : (1.0 - ((t - 0.72) / 0.28)).clamp(0.0, 1.0);
        final opacity = (appear * fadeOut * (_failing ? 0.55 : 1.0))
            .clamp(0.0, 1.0);
        final scale = (0.55 + 0.45 * appear) * (t > 0.78 ? (1.1 - 0.35 * ((t - 0.78) / 0.22)) : 1.0);

        // Trajectoire : montée dominante bas → haut + légère dérive.
        final lift = size.height * (0.52 + 0.06 * math.sin(t * math.pi));
        final drift = size.width * 0.08 * math.sin(t * math.pi * 0.9);
        final failDrop = _failing ? 18.0 * (_c.value) : 0.0;
        final dx = origin.dx + drift * t - 14;
        final dy = origin.dy - lift * _easeOutAccel(t) - failDrop;

        // Rotation naturelle type lancer d’avion.
        final rot = -0.35 + (-0.45 * t) + (_failing ? 0.18 : 0.0);

        return Positioned(
          left: dx,
          top: dy,
          child: Opacity(
            opacity: opacity,
            child: Transform.rotate(
              angle: rot,
              child: Transform.scale(
                scale: scale.clamp(0.2, 1.15),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(40, 40),
                        painter: FunetPaperPlaneTrailPainter(
                          progress: t,
                          color: planeColor,
                        ),
                      ),
                      FunetPaperPlaneIcon(
                        size: 28,
                        color: planeColor,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Accélération douce en début de vol.
  double _easeOutAccel(double t) {
    final x = t.clamp(0.0, 1.0);
    return x * x * (3 - 2 * x) * (0.85 + 0.15 * x);
  }
}

/// Helper : joue depuis le coin bas-droit (JARVIS hors Chat).
void playFunetGlobalSendFromBottom(BuildContext context, {Color? color}) {
  final size = MediaQuery.sizeOf(context);
  final pad = MediaQuery.paddingOf(context);
  FunetGlobalSendAnimationController.instance.play(
    origin: Offset(size.width * 0.82, size.height - pad.bottom - 96),
    color: color,
    screenSize: size,
  );
}
