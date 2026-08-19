import 'package:flutter/material.dart';

/// Géométrie de bulle FUNET — forme + regroupement.
///
/// Nip WhatsApp discret sur [showTail] ; rayons asymétriques pour les groupes.
class FunetChatBubbleClipper extends CustomClipper<Path> {
  const FunetChatBubbleClipper({
    required this.isMine,
    required this.showTail,
    this.radius = 20,
    this.borderRadius,
  });

  final bool isMine;
  final bool showTail;
  final double radius;

  /// Rayons par coin (groupement). Sinon [radius] uniforme.
  final BorderRadius? borderRadius;

  /// Réserve horizontale du nip WhatsApp (paddings amont inchangés).
  static const double tipInset = 8;

  /// Alias historique — paddings reçus.
  static const double receivedTipInset = tipInset;

  BorderRadius get _br =>
      borderRadius ?? BorderRadius.circular(radius);

  @override
  Path getClip(Size size) {
    if (!showTail) {
      return Path()..addRRect(_br.toRRect(Offset.zero & size));
    }
    return isMine ? _whatsAppOutgoing(size) : _whatsAppIncoming(size);
  }

  Path _whatsAppIncoming(Size size) {
    final br = _br;
    final tl = br.topLeft.x.clamp(8.0, size.shortestSide / 2);
    final tr = br.topRight.x.clamp(8.0, size.shortestSide / 2);
    final brR = br.bottomRight.x.clamp(8.0, size.shortestSide / 2);
    final bl = br.bottomLeft.x.clamp(8.0, size.shortestSide / 2);
    const nip = tipInset;
    final w = size.width;
    final h = size.height;

    final path = Path();
    path.moveTo(nip, 11);
    path.lineTo(nip, h - bl);
    path.arcToPoint(Offset(nip + bl, h), radius: Radius.circular(bl));
    path.lineTo(w - brR, h);
    path.arcToPoint(Offset(w, h - brR), radius: Radius.circular(brR));
    path.lineTo(w, tr);
    path.arcToPoint(Offset(w - tr, 0), radius: Radius.circular(tr));
    path.lineTo(nip + 7, 0);

    path.cubicTo(
      nip + 2.8,
      0,
      nip * 0.42,
      0.25,
      0.45,
      1.1,
    );
    path.cubicTo(
      0.05,
      3.8,
      nip * 0.62,
      7.2,
      nip,
      11,
    );

    path.close();
    // tl unused when tail — top-left is nip; keep for API symmetry
    assert(tl >= 0);
    return path;
  }

  Path _whatsAppOutgoing(Size size) {
    final br = _br;
    final tl = br.topLeft.x.clamp(8.0, size.shortestSide / 2);
    final tr = br.topRight.x.clamp(8.0, size.shortestSide / 2);
    final brR = br.bottomRight.x.clamp(8.0, size.shortestSide / 2);
    final bl = br.bottomLeft.x.clamp(8.0, size.shortestSide / 2);
    const nip = tipInset;
    final w = size.width;
    final h = size.height;
    final bodyR = w - nip;

    final path = Path();
    path.moveTo(tl, 0);
    path.lineTo(bodyR - 7, 0);

    path.cubicTo(
      bodyR - 2.8,
      0,
      w - nip * 0.42,
      0.25,
      w - 0.45,
      1.1,
    );
    path.cubicTo(
      w - 0.05,
      3.8,
      w - nip * 0.62,
      7.2,
      bodyR,
      11,
    );

    path.lineTo(bodyR, h - brR);
    path.arcToPoint(Offset(bodyR - brR, h), radius: Radius.circular(brR));
    path.lineTo(bl, h);
    path.arcToPoint(Offset(0, h - bl), radius: Radius.circular(bl));
    path.lineTo(0, tl);
    path.arcToPoint(Offset(tl, 0), radius: Radius.circular(tl));
    path.close();
    assert(tr >= 0);
    return path;
  }

  @override
  bool shouldReclip(covariant FunetChatBubbleClipper oldClipper) {
    return oldClipper.isMine != isMine ||
        oldClipper.showTail != showTail ||
        oldClipper.radius != radius ||
        oldClipper.borderRadius != borderRadius;
  }
}
