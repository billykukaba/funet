import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/reactions/funet_comment_icon.dart';

/// Bulle de commentaire — même glyphe que la barre de publication.
class FunetCommentGlyph extends StatelessWidget {
  const FunetCommentGlyph({
    super.key,
    this.size = 24,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return FunetCommentIcon(
      size: size,
      color: color ?? FunetColors.cyan,
    );
  }
}
