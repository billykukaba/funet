import 'package:flutter/material.dart';

/// Une seule vidéo à la fois : celle qui occupe le plus l’écran.
class FunetVideoAutoplayHub extends ChangeNotifier {
  FunetVideoAutoplayHub._();

  static final instance = FunetVideoAutoplayHub._();

  String? activeId;

  void claim(String id) {
    if (activeId == id) return;
    activeId = id;
    notifyListeners();
  }

  void release(String id) {
    if (activeId != id) return;
    activeId = null;
    notifyListeners();
  }
}

/// Détecte le défilement et lance la vidéo quand elle est à l’écran.
///
/// [enabled] reste faux dans Tendances : la lecture ne démarre pas seule.
/// [showProgressBar] : barre décorative ; désactivée si [FunetControllableVideo]
/// fournit déjà pause / seek / durée.
class FunetScrollAutoplay extends StatefulWidget {
  const FunetScrollAutoplay({
    super.key,
    required this.videoId,
    required this.child,
    this.enabled = true,
    this.showProgressBar = true,
  });

  final String videoId;
  final Widget child;
  final bool enabled;
  final bool showProgressBar;

  static bool isPlaying(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_AutoplayScope>();
    return scope?.playing ?? false;
  }

  @override
  State<FunetScrollAutoplay> createState() => _FunetScrollAutoplayState();
}

class _FunetScrollAutoplayState extends State<FunetScrollAutoplay> {
  ScrollPosition? _position;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    FunetVideoAutoplayHub.instance.addListener(_onHub);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (next != _position) {
      _position?.removeListener(_onScroll);
      _position = next;
      _position?.addListener(_onScroll);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  @override
  void dispose() {
    _position?.removeListener(_onScroll);
    FunetVideoAutoplayHub.instance.removeListener(_onHub);
    FunetVideoAutoplayHub.instance.release(widget.videoId);
    super.dispose();
  }

  void _onHub() {
    final playing =
        widget.enabled && FunetVideoAutoplayHub.instance.activeId == widget.videoId;
    if (playing == _playing || !mounted) return;
    setState(() => _playing = playing);
  }

  void _onScroll() {
    if (!mounted || !widget.enabled) return;
    final box = context.findRenderObject();
    final scrollable = Scrollable.maybeOf(context);
    final viewport = scrollable?.context.findRenderObject();
    if (box is! RenderBox ||
        viewport is! RenderBox ||
        !box.hasSize ||
        !box.attached ||
        !viewport.hasSize) {
      return;
    }
    final topLeft = box.localToGlobal(Offset.zero, ancestor: viewport);
    final rect = topLeft & box.size;
    final view = Offset.zero & viewport.size;
    final hit = rect.intersect(view);
    final fraction = box.size.height <= 0 || hit.height <= 0
        ? 0.0
        : hit.height / box.size.height;
    if (fraction >= 0.55) {
      FunetVideoAutoplayHub.instance.claim(widget.videoId);
    } else {
      FunetVideoAutoplayHub.instance.release(widget.videoId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _AutoplayScope(
      playing: _playing,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          if (_playing && widget.showProgressBar)
            const Positioned(
              left: 12,
              right: 12,
              bottom: 8,
              child: _AutoplayBar(),
            ),
        ],
      ),
    );
  }
}

class _AutoplayScope extends InheritedWidget {
  const _AutoplayScope({required this.playing, required super.child});

  final bool playing;

  @override
  bool updateShouldNotify(_AutoplayScope oldWidget) => playing != oldWidget.playing;
}

class _AutoplayBar extends StatefulWidget {
  const _AutoplayBar();

  @override
  State<_AutoplayBar> createState() => _AutoplayBarState();
}

class _AutoplayBarState extends State<_AutoplayBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        height: 3,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return LinearProgressIndicator(
              value: _controller.value,
              backgroundColor: const Color(0x66FFFFFF),
              color: Colors.white,
            );
          },
        ),
      ),
    );
  }
}
