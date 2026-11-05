import 'package:flutter/material.dart';

/// Géométrie de bulle FUNET — forme uniquement.
///
/// Corps très arrondi, extrémité basse externe plus fine (style messagerie
/// premium). La pointe fait partie du path : pas de triangle séparé.
///
/// [tipInset] conserve la réserve horizontale utilisée par le layout amont
/// (nom d’expéditeur, etc.).
class FunetChatBubbleClipper extends CustomClipper<Path> {
  const FunetChatBubbleClipper({
    required this.isMine,
    required this.showTail,
    this.radius = 20,
  });

  final bool isMine;
  final bool showTail;
  final double radius;

  /// Réserve horizontale pour alignements (paddings amont inchangés).
  static const double tipInset = 8;

  /// Coin « pointe » — fin sans rupture visuelle.
  static const double tipRadius = 5;

  @override
  Path getClip(Size size) {
    if (size.isEmpty) return Path();

    final r = radius.clamp(10.0, size.shortestSide / 2);
    final tip = showTail ? tipRadius : r;

    if (!showTail) {
      return Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Offset.zero & size,
            Radius.circular(r),
          ),
        );
    }

    return Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Offset.zero & size,
          topLeft: Radius.circular(r),
          topRight: Radius.circular(r),
          bottomLeft: Radius.circular(isMine ? r : tip),
          bottomRight: Radius.circular(isMine ? tip : r),
        ),
      );
  }

  @override
  bool shouldReclip(covariant FunetChatBubbleClipper oldClipper) {
    return oldClipper.isMine != isMine ||
        oldClipper.showTail != showTail ||
        oldClipper.radius != radius;
  }
}
