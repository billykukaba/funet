import 'package:flutter/material.dart';
import 'package:funet/core/widgets/funet_chat_bubble_border.dart';

/// ============================================================
/// FUNET — PREMIUM MESSAGE BUBBLE
/// ============================================================
///
/// Forme :
/// - corps arrondi harmonieux
/// - extrémité basse externe plus fine (dernière bulle du groupe)
/// - pas de triangle / nip séparé
///
/// Largeur adaptative, couleurs et contenu inchangés côté métier.
/// ============================================================

class FunetPremiumMessageBubble extends StatelessWidget {
  final Widget child;

  /// true = message envoyé par l'utilisateur courant.
  /// false = message reçu.
  final bool isMine;

  /// Affiche la pointe fine (dernière bulle d’un groupe).
  final bool showTail;

  /// Couleur de la bulle reçue.
  final Color receivedColor;

  /// Couleur de la bulle envoyée.
  final Color sentColor;

  /// Couleur du texte reçu.
  final Color receivedTextColor;

  /// Couleur du texte envoyé.
  final Color sentTextColor;

  /// Largeur maximale relative à l'écran.
  final double maxWidthFactor;

  /// Espacement interne horizontal.
  final double horizontalPadding;

  /// Espacement interne vertical.
  final double verticalPadding;

  /// Rayon principal de la bulle.
  final double radius;

  const FunetPremiumMessageBubble({
    super.key,
    required this.child,
    required this.isMine,
    required this.receivedColor,
    required this.sentColor,
    required this.receivedTextColor,
    required this.sentTextColor,
    this.showTail = true,
    this.maxWidthFactor = 0.78,
    this.horizontalPadding = 14,
    this.verticalPadding = 9,
    this.radius = 19,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (
        BuildContext context,
        BoxConstraints constraints,
      ) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;

        final maxBubbleWidth = availableWidth * maxWidthFactor;
        final fill = isMine ? sentColor : receivedColor;

        return Align(
          alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxBubbleWidth,
            ),
            child: ClipPath(
              clipper: FunetChatBubbleClipper(
                isMine: isMine,
                showTail: showTail,
                radius: radius,
              ),
              child: ColoredBox(
                color: fill,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: verticalPadding,
                  ),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      color: isMine ? sentTextColor : receivedTextColor,
                    ),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
