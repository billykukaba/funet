import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/widgets/funet_living_icon.dart';

/// Bouton capsule circulaire FUNET — cercle noir + icône blanche.
///
/// Utilisé pour retour, ⋮, et base visuelle des appels.
class FunetCircleActionButton extends StatefulWidget {
  const FunetCircleActionButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = 36,
    this.iconSize,
    this.filled = true,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final double size;
  final double? iconSize;
  final bool filled;

  @override
  State<FunetCircleActionButton> createState() =>
      _FunetCircleActionButtonState();
}

class _FunetCircleActionButtonState extends State<FunetCircleActionButton> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final iconSz = widget.iconSize ?? widget.size * 0.48;
    final reduce = FunetMotion.reduce(context);
    final scale = _pressed ? 0.92 : 1.0;

    final face = AnimatedScale(
      scale: reduce ? 1 : scale,
      duration: FunetMotion.duration(context, FunetMotion.fast),
      curve: Curves.easeOutCubic,
      child: FunetLivingIcon(
        selected: false,
        enableBreath: false,
        child: Container(
          width: widget.size,
          height: widget.size,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Colors.black,
            shape: BoxShape.circle,
          ),
          child: FunetIcon(
            widget.icon,
            color: Colors.white,
            size: iconSz,
            filled: widget.filled,
          ),
        ),
      ),
    );

    return Tooltip(
      message: widget.tooltip ?? '',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: widget.onPressed,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: face,
          ),
        ),
      ),
    );
  }
}

/// Bouton d’appel FUNET — cercle noir + icône blanche (audio / vidéo / raccrocher).
class FunetCallActionButton extends StatelessWidget {
  const FunetCallActionButton({
    super.key,
    required this.kind,
    required this.onPressed,
    this.tooltip,
    this.size = 36,
    this.iconSize,
  });

  final FunetCallActionKind kind;
  final VoidCallback onPressed;
  final String? tooltip;
  final double size;
  final double? iconSize;

  IconData get _symbol => switch (kind) {
        FunetCallActionKind.audio => FunetSymbols.call,
        FunetCallActionKind.video => FunetSymbols.videocam,
        FunetCallActionKind.hangUp => FunetSymbols.callEnd,
      };

  String get _defaultTooltip => switch (kind) {
        FunetCallActionKind.audio => 'Appel vocal',
        FunetCallActionKind.video => 'Appel vidéo',
        FunetCallActionKind.hangUp => 'Raccrocher',
      };

  @override
  Widget build(BuildContext context) {
    return FunetCircleActionButton(
      icon: _symbol,
      onPressed: onPressed,
      tooltip: tooltip ?? _defaultTooltip,
      size: size,
      iconSize: iconSize,
      filled: true,
    );
  }
}

enum FunetCallActionKind {
  audio,
  video,
  hangUp,
}

/// Paire caméra + téléphone (réf. design produit).
class FunetCallIconsPair extends StatelessWidget {
  const FunetCallIconsPair({
    super.key,
    required this.onVideo,
    required this.onAudioOrHangUp,
    this.hangUpStyle = false,
    this.size = 48,
    this.gap = 24,
  });

  final VoidCallback onVideo;
  final VoidCallback onAudioOrHangUp;
  final bool hangUpStyle;
  final double size;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FunetCallActionButton(
          kind: FunetCallActionKind.video,
          size: size,
          onPressed: onVideo,
        ),
        SizedBox(width: gap),
        FunetCallActionButton(
          kind: hangUpStyle
              ? FunetCallActionKind.hangUp
              : FunetCallActionKind.audio,
          size: size,
          onPressed: onAudioOrHangUp,
        ),
      ],
    );
  }
}
