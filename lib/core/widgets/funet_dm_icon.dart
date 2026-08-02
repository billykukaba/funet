import 'package:flutter/material.dart';
import 'package:funet/core/widgets/funet_x_message_icon.dart';

/// @deprecated Use [FunetXMessageGlyph] — kept for import compatibility.
typedef FunetDmGlyph = FunetXMessageGlyph;

/// @deprecated Use [FunetXMessageButton].
class FunetDmIconButton extends StatelessWidget {
  const FunetDmIconButton({
    super.key,
    this.onTap,
    this.size = 18,
    this.diameter = 40,
    this.tooltip,
  });

  final VoidCallback? onTap;
  final double size;
  final double diameter;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return FunetXMessageButton(
      onTap: onTap,
      size: size,
      diameter: diameter,
      tooltip: tooltip,
    );
  }
}

/// @deprecated Use [FunetXMessageNavIcon].
class FunetDmNavIcon extends StatelessWidget {
  const FunetDmNavIcon({super.key, this.selected = false});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return FunetXMessageNavIcon(selected: selected);
  }
}

/// @deprecated Use [FunetXMessageButton].
class FunetDmIcon extends StatelessWidget {
  const FunetDmIcon({
    super.key,
    this.size = 22,
    this.diameter = 40,
    this.selected = false,
    this.interactive = false,
    this.onTap,
    this.tooltip,
  });

  final double size;
  final double diameter;
  final bool selected;
  final bool interactive;
  final VoidCallback? onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return FunetXMessageButton(
      onTap: interactive || onTap != null ? onTap : null,
      size: size,
      diameter: diameter,
      tooltip: tooltip,
      selected: selected,
    );
  }
}
