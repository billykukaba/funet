import 'package:flutter/material.dart';
import 'package:funet/core/video/funet_active_video_controller.dart';

/// Rapporte la fraction visible d’une carte vidéo au contrôleur actif.
class FunetVideoFocusBinder extends StatefulWidget {
  const FunetVideoFocusBinder({
    super.key,
    required this.videoId,
    required this.child,
  });

  final String videoId;
  final Widget child;

  @override
  State<FunetVideoFocusBinder> createState() => _FunetVideoFocusBinderState();
}

class _FunetVideoFocusBinderState extends State<FunetVideoFocusBinder> {
  final _key = GlobalKey();
  late final VoidCallback _scan;

  @override
  void initState() {
    super.initState();
    _scan = _report;
    FunetActiveVideoController.instance.registerScanner(_scan);
    WidgetsBinding.instance.addPostFrameCallback((_) => _report());
  }

  @override
  void didUpdateWidget(covariant FunetVideoFocusBinder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoId != widget.videoId) {
      FunetActiveVideoController.instance.unregister(oldWidget.videoId);
      WidgetsBinding.instance.addPostFrameCallback((_) => _report());
    }
  }

  @override
  void dispose() {
    FunetActiveVideoController.instance.unregisterScanner(_scan);
    FunetActiveVideoController.instance.unregister(widget.videoId);
    super.dispose();
  }

  void _report() {
    if (!mounted) return;
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) {
      FunetActiveVideoController.instance.reportVisibility(widget.videoId, 0);
      return;
    }

    final topLeft = box.localToGlobal(Offset.zero);
    final size = box.size;
    final media = MediaQuery.maybeOf(context);
    if (media == null) return;

    final screen = media.size;
    final bottomChrome = media.padding.bottom + 72;
    final view = Rect.fromLTRB(0, media.padding.top, screen.width,
        screen.height - bottomChrome);
    final card = topLeft & size;
    final overlap = card.intersect(view);
    if (overlap.isEmpty || size.height <= 0 || size.width <= 0) {
      FunetActiveVideoController.instance.reportVisibility(widget.videoId, 0);
      return;
    }
    final fraction =
        (overlap.width * overlap.height) / (size.width * size.height);
    FunetActiveVideoController.instance
        .reportVisibility(widget.videoId, fraction);
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(
      key: _key,
      child: widget.child,
    );
  }
}
