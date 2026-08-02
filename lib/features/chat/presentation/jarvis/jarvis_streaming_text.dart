import 'dart:async';

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_motion.dart';

/// Affiche un texte par fragments cohérents (prépare un futur streaming réel).
class JarvisStreamingText extends StatefulWidget {
  const JarvisStreamingText({
    super.key,
    required this.fullText,
    required this.onComplete,
    this.onChunk,
    this.cancelled,
    this.chunkInterval = const Duration(milliseconds: 42),
  });

  final String fullText;
  final VoidCallback onComplete;
  final ValueChanged<String>? onChunk;
  final ValueNotifier<bool>? cancelled;
  final Duration chunkInterval;

  @override
  State<JarvisStreamingText> createState() => _JarvisStreamingTextState();
}

class _JarvisStreamingTextState extends State<JarvisStreamingText> {
  String _visible = '';
  Timer? _timer;
  var _index = 0;
  List<String> _chunks = const [];

  @override
  void initState() {
    super.initState();
    _chunks = _splitChunks(widget.fullText);
    widget.cancelled?.addListener(_onCancelFlag);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _start();
    });
  }

  @override
  void didUpdateWidget(covariant JarvisStreamingText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fullText != widget.fullText) {
      _timer?.cancel();
      _visible = '';
      _index = 0;
      _chunks = _splitChunks(widget.fullText);
      _start();
    }
  }

  @override
  void dispose() {
    widget.cancelled?.removeListener(_onCancelFlag);
    _timer?.cancel();
    super.dispose();
  }

  void _onCancelFlag() {
    if (widget.cancelled?.value == true) {
      _timer?.cancel();
      widget.onComplete();
    }
  }

  void _start() {
    final reduce = FunetMotion.reduce(context);
    if (reduce || _chunks.isEmpty) {
      _visible = widget.fullText;
      widget.onChunk?.call(_visible);
      widget.onComplete();
      return;
    }

    _timer = Timer.periodic(widget.chunkInterval, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (widget.cancelled?.value == true) {
        timer.cancel();
        widget.onComplete();
        return;
      }
      if (_index >= _chunks.length) {
        timer.cancel();
        widget.onComplete();
        return;
      }
      setState(() {
        _visible += _chunks[_index];
        _index++;
      });
      widget.onChunk?.call(_visible);
    });
  }

  static List<String> _splitChunks(String text) {
    if (text.isEmpty) return const [];
    final parts = <String>[];
    final buffer = StringBuffer();
    for (final rune in text.runes) {
      buffer.writeCharCode(rune);
      final s = buffer.toString();
      final last = String.fromCharCode(rune);
      if (s.length >= 18 ||
          last == ' ' ||
          last == '\n' ||
          last == '.' ||
          last == '!' ||
          last == '?' ||
          last == ',') {
        parts.add(s);
        buffer.clear();
      }
    }
    if (buffer.isNotEmpty) parts.add(buffer.toString());
    return parts;
  }

  @override
  Widget build(BuildContext context) {
    final showCursor = _index < _chunks.length &&
        widget.cancelled?.value != true &&
        !FunetMotion.reduce(context);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: _visible,
            style: const TextStyle(
              color: FunetColorRoles.textPrimary,
              fontSize: 15.5,
              height: 1.45,
            ),
          ),
          if (showCursor)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: _BlinkCursor(),
            ),
        ],
      ),
    );
  }
}

class _BlinkCursor extends StatefulWidget {
  @override
  State<_BlinkCursor> createState() => _BlinkCursorState();
}

class _BlinkCursorState extends State<_BlinkCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _c,
      child: Container(
        width: 7,
        height: 16,
        margin: const EdgeInsets.only(left: 2),
        color: FunetColorRoles.textPrimary,
      ),
    );
  }
}
