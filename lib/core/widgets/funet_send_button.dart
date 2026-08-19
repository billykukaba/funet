import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_icons.dart';

/// Glyph officiel d’envoi FUNET — avion papier (jamais Symbols.send / play).
///
/// Utiliser pour [IconButton], listes, chips, etc.
class FunetSendIcon extends StatelessWidget {
  const FunetSendIcon({
    super.key,
    this.size = 20,
    this.color,
    this.opticalAlign = true,
  });

  final double size;
  final Color? color;

  /// Décalage + rotation utilisés par le bouton circulaire messagerie.
  final bool opticalAlign;

  /// Token unique — source de vérité pour tout l’app.
  static const IconData iconData = FunetSymbols.sendPlane;

  /// Angle officiel de l’avion papier (radians).
  static const double tilt = -0.55;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      iconData,
      size: size,
      color: color ?? FunetColorRoles.onPrimaryAction,
    );
    if (!opticalAlign) return icon;
    final s = size / 22.0;
    return Transform.translate(
      offset: Offset(1.2 * s, -0.5 * s),
      child: Transform.rotate(
        angle: tilt,
        child: icon,
      ),
    );
  }
}

/// Bouton Envoyer circulaire officiel — même rendu partout (chat, live, story…).
class FunetSendButton extends StatefulWidget {
  const FunetSendButton({
    super.key,
    required this.onPressed,
    this.size = 44,
    this.enabled = true,
    this.tooltip = 'Envoyer',
  });

  final VoidCallback? onPressed;
  final double size;
  final bool enabled;
  final String tooltip;

  @override
  State<FunetSendButton> createState() => _FunetSendButtonState();
}

class _FunetSendButtonState extends State<FunetSendButton> {
  var _pressed = false;

  bool get _canTap => widget.enabled && widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        enabled: _canTap,
        label: widget.tooltip,
        child: GestureDetector(
          onTapDown: _canTap ? (_) => setState(() => _pressed = true) : null,
          onTapUp: _canTap
              ? (_) {
                  setState(() => _pressed = false);
                  widget.onPressed?.call();
                }
              : null,
          onTapCancel:
              _canTap ? () => setState(() => _pressed = false) : null,
          child: AnimatedScale(
            scale: _pressed ? 0.90 : 1,
            duration: const Duration(milliseconds: 100),
            curve: Curves.easeOut,
            child: Material(
              color: _canTap
                  ? FunetColorRoles.primaryAction
                  : FunetColorRoles.primaryAction.withOpacity(0.45),
              shape: const CircleBorder(),
              elevation: 0,
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: Center(
                  child: FunetSendIcon(
                    size: widget.size * 0.48,
                    color: FunetColorRoles.onPrimaryAction,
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
