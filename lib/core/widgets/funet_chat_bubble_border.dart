import 'package:flutter/material.dart';

/// Géométrie de bulle WhatsApp — forme uniquement.
///
/// Nip (oreille) au coin supérieur externe, comme WhatsApp.
/// [tipInset] reste à 8 pour ne pas modifier paddings / layout amont.
class FunetChatBubbleClipper extends CustomClipper<Path> {
  const FunetChatBubbleClipper({
    required this.isMine,
    required this.showTail,
    this.radius = 20,
  });

  final bool isMine;
  final bool showTail;
  final double radius;

  /// Réserve horizontale du nip WhatsApp (paddings amont inchangés).
  static const double tipInset = 8;

  @override
  Path getClip(Size size) {
    if (!showTail) {
      return Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            Offset.zero & size,
            Radius.circular(radius),
          ),
        );
    }
    return isMine ? _whatsAppOutgoing(size) : _whatsAppIncoming(size);
  }

  /// Reçu — nip WhatsApp en haut à gauche.
  Path _whatsAppIncoming(Size size) {
    final r = radius.clamp(8.0, size.shortestSide / 2);
    const nip = tipInset;
    final w = size.width;
    final h = size.height;
    final rr = Radius.circular(r);

    final path = Path();
    // Point d’ancrage sous le nip, flanc gauche du corps
    path.moveTo(nip, 11);
    path.lineTo(nip, h - r);
    path.arcToPoint(Offset(nip + r, h), radius: rr);
    path.lineTo(w - r, h);
    path.arcToPoint(Offset(w, h - r), radius: rr);
    path.lineTo(w, r);
    path.arcToPoint(Offset(w - r, 0), radius: rr);
    path.lineTo(nip + 7, 0);

    // Oreille WhatsApp (incoming) — courbes continues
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
    return path;
  }

  /// Envoyé — nip WhatsApp en haut à droite.
  Path _whatsAppOutgoing(Size size) {
    final r = radius.clamp(8.0, size.shortestSide / 2);
    const nip = tipInset;
    final w = size.width;
    final h = size.height;
    final bodyR = w - nip;
    final rr = Radius.circular(r);

    final path = Path();
    path.moveTo(r, 0);
    path.lineTo(bodyR - 7, 0);

    // Oreille WhatsApp (outgoing)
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

    path.lineTo(bodyR, h - r);
    path.arcToPoint(Offset(bodyR - r, h), radius: rr);
    path.lineTo(r, h);
    path.arcToPoint(Offset(0, h - r), radius: rr);
    path.lineTo(0, r);
    path.arcToPoint(Offset(r, 0), radius: rr);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant FunetChatBubbleClipper oldClipper) {
    return oldClipper.isMine != isMine ||
        oldClipper.showTail != showTail ||
        oldClipper.radius != radius;
  }
}
