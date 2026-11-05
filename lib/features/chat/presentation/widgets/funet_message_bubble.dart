import 'package:flutter/material.dart';
import 'package:funet/features/chat/presentation/widgets/funet_premium_message_bubble.dart';
import 'package:funet/features/chat/theme/funet_conversation_themes.dart';

/// ===============================================================
/// FUNET — MESSAGE BUBBLE
/// ===============================================================
///
/// Adaptateur visuel. Le contenu du message est inchangé.
/// La forme est [FunetPremiumMessageBubble] : corps arrondi,
/// extrémité fine si [showTail]. Couleurs = thème de conversation.
///
/// IMPORTANT :
///
/// Ce composant contrôle uniquement le rendu visuel de la bulle.
/// Il ne gère :
/// - ni l'envoi ;
/// - ni la réception ;
/// - ni le stockage ;
/// - ni les réactions ;
/// - ni les pièces jointes ;
/// - ni les notifications.
///
/// ===============================================================

enum FunetMessageBubbleSide {
  left,
  right,
}

class FunetMessageBubble extends StatelessWidget {
  const FunetMessageBubble({
    super.key,
    required this.child,
    required this.side,
    required this.theme,
    this.showTail = true,
    this.maxWidth,
    this.semanticLabel,
  });

  /// Contenu actuel du message.
  ///
  /// Le widget existant de FUNET peut être placé ici.
  final Widget child;

  /// Côté du message.
  ///
  /// left  = message reçu
  /// right = message envoyé
  final FunetMessageBubbleSide side;

  final FunetConversationTheme theme;

  /// Pointe fine sur la dernière bulle du groupe.
  final bool showTail;

  /// Plafond déjà calculé par la conversation.
  /// Sans valeur, la bulle prend 78 % de la largeur disponible.
  final double? maxWidth;

  final String? semanticLabel;

  Color _ink(Color fill, {required bool sent}) {
    if (fill.computeLuminance() > 0.55) {
      return const Color(0xFF111111);
    }
    if (sent) return Colors.white;
    final text = theme.textColor;
    return text.computeLuminance() > 0.45 ? text : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final received = theme.id == FunetConversationThemeId.funetBlue
        ? const Color(0xFFE8F1FA)
        : theme.incomingBubbleColor;
    final sent = theme.outgoingBubbleColor;
    final bubble = FunetPremiumMessageBubble(
      isMine: side == FunetMessageBubbleSide.right,
      showTail: showTail,
      receivedColor: received,
      sentColor: sent,
      receivedTextColor: _ink(received, sent: false),
      sentTextColor: _ink(sent, sent: true),
      maxWidthFactor: maxWidth == null ? 0.78 : 1,
      child: child,
    );
    return Semantics(
      label: semanticLabel,
      container: true,
      child: maxWidth == null
          ? bubble
          : ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth!),
              child: bubble,
            ),
    );
  }
}

/// ===============================================================
/// MESSAGE CONTENT
/// ===============================================================
///
/// Widget pratique permettant de conserver :
///
/// - texte ;
/// - emoji ;
/// - heure ;
/// - statut de lecture.
///
/// Il ne modifie pas le contenu.
/// ===============================================================

class FunetMessageBubbleContent extends StatelessWidget {
  const FunetMessageBubbleContent({
    super.key,
    required this.text,
    required this.time,
    this.isMine = false,
    this.isRead = false,
    this.textStyle,
    this.timeStyle,
  });

  final String text;
  final String time;

  final bool isMine;
  final bool isRead;

  final TextStyle? textStyle;
  final TextStyle? timeStyle;

  @override
  Widget build(BuildContext context) {
    final ink = DefaultTextStyle.of(context).style.color ?? const Color(0xFF111111);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            text,
            style: textStyle ??
                const TextStyle(
                  fontSize: 15.5,
                  height: 1.28,
                  fontWeight: FontWeight.w400,
                ),
          ),
        ),
        const SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              time,
              style: timeStyle ??
                  TextStyle(
                    color: ink.withValues(alpha: 0.62),
                    fontSize: 10.5,
                    height: 1,
                  ),
            ),
            if (isMine) ...[
              const SizedBox(width: 4),
              Icon(
                isRead ? Icons.done_all_rounded : Icons.done_rounded,
                size: 14,
                color: ink.withValues(alpha: isRead ? 0.9 : 0.62),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
