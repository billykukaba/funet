import 'package:flutter/material.dart';
import 'package:funet/core/widgets/funet_x_message_icon.dart';

/// @deprecated Use [FunetXMessageGlyph].
typedef FunetTelegramXGlyph = FunetXMessageGlyph;

/// @deprecated Use [FunetXMessageNavIcon].
class FunetChatNavIcon extends StatelessWidget {
  const FunetChatNavIcon({super.key, this.selected = false});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return FunetXMessageNavIcon(selected: selected);
  }
}
