import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_chat_bubble_border.dart';
import 'package:funet/core/widgets/funet_loader.dart';
import 'package:funet/core/widgets/funet_voice_comment_tile.dart';
import 'package:funet/core/widgets/funet_voice_player.dart';

/// Bulle de conversation FUNET — structure fidèle à la référence premium.
///
/// Reçu : nom juste au-dessus · avatar rond à gauche (hors bulle) · bulle.
/// Envoyé : bulle FUNET alignée à droite, sans avatar.
/// Couleurs = palette FUNET, légèrement adaptées au fond de discussion.
class FunetFlowBubble extends StatelessWidget {
  const FunetFlowBubble({
    super.key,
    required this.message,
    this.showTail = true,
    this.showTime = true,
    this.showAvatar = true,
    this.showSenderName = true,
    this.senderName,
    this.senderAvatarUrl,
    this.onLongPress,
    this.onRetry,
    this.onAvatarTap,
  });

  final FunetChatMessage message;
  final bool showTail;
  final bool showTime;
  final bool showAvatar;
  final bool showSenderName;
  final String? senderName;
  final String? senderAvatarUrl;
  final VoidCallback? onLongPress;
  final VoidCallback? onRetry;
  final VoidCallback? onAvatarTap;

  /// Bleu marque FUNET — surface vitrée (pas trop opaque, pas trop claire).
  static const _sentFill = Color(0x9900A3FF);

  /// Blanc cassé translucide — laisse voir le fond tout en restant lisible.
  static const _receivedFill = Color(0xBFF5F7FA);
  static const _receivedText = Color(0xFF0E1216);
  static const _sentBorder = Color(0x55FFFFFF);
  static const _receivedBorder = Color(0x33FFFFFF);

  /// Estime la luminance du fond chat pour un micro-ajustement des bulles.
  static double chatBackdropLuminance() {
    final cfg =
        FunetBackgroundStore.instance.resolved(FunetBackgroundScope.chat);
    if (cfg.solidColor != null) {
      return cfg.solidColor!.computeLuminance();
    }
    final grads = cfg.gradientColors;
    if (grads != null && grads.isNotEmpty) {
      var sum = 0.0;
      for (final c in grads) {
        sum += c.computeLuminance();
      }
      return sum / grads.length;
    }
    // Image / vidéo : scrim sombre → fond plutôt sombre.
    return (0.22 * (1 - cfg.scrimOpacity)).clamp(0.05, 0.45);
  }

  /// Teinte subtile selon le fond — identité conservée.
  static ({Color fill, Color border, Color text}) paletteFor({
    required bool mine,
    required double luminance,
  }) {
    if (mine) {
      // Fond clair → bleu un peu plus soutenu ; fond sombre → inchangé.
      final fill = luminance > 0.45
          ? Color.lerp(_sentFill, const Color(0xCC0090E0), 0.28)!
          : luminance < 0.12
              ? Color.lerp(_sentFill, const Color(0xAA33B4FF), 0.12)!
              : _sentFill;
      return (fill: fill, border: _sentBorder, text: FunetColors.white);
    }

    // Reçu : sur fond clair, perle un peu plus opaque ; sur fond sombre, plus douce.
    final fill = luminance > 0.45
        ? Color.lerp(_receivedFill, const Color(0xE8EEF1F4), 0.35)!
        : luminance < 0.12
            ? Color.lerp(_receivedFill, const Color(0xD8FFFFFF), 0.18)!
            : _receivedFill;
    final text = luminance > 0.55
        ? const Color(0xFF0A0E12)
        : _receivedText;
    final border = luminance > 0.45
        ? const Color(0x28000000)
        : _receivedBorder;
    return (fill: fill, border: border, text: text);
  }

  @override
  Widget build(BuildContext context) {
    if (message.isDeleted) {
      return Align(
        alignment:
            message.isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Text(
            'Ce message a été supprimé',
            style: FunetTypography.labelMedium(
              color: FunetColorRoles.tertiaryText,
            ).copyWith(fontStyle: FontStyle.italic),
          ),
        ),
      );
    }

    final mine = message.isMine;
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < 400;
    final wide = size.width >= 900;

    // Proportions proches de la référence, adaptées Web / Android.
    final avatarSize = compact ? 30.0 : (wide ? 34.0 : 32.0);
    final avatarGap = compact ? 8.0 : 9.0;
    final maxFrac = compact ? 0.78 : (wide ? 0.55 : 0.72);
    final maxBubbleW =
        (size.width * maxFrac - (mine ? 0 : avatarSize + avatarGap))
            .clamp(132.0, wide ? 480.0 : 420.0);

    final vPad = showTail ? 5.0 : 1.0;

    if (mine) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: vPad),
        child: Align(
          alignment: Alignment.centerRight,
          child: _BubbleColumn(
            mine: true,
            maxBubbleW: maxBubbleW,
            showTail: showTail,
            showTime: showTime,
            showSenderName: false,
            senderName: null,
            message: message,
            onLongPress: onLongPress,
            onRetry: onRetry,
          ),
        ),
      );
    }

    // Reçu : avatar à gauche (hors bulle) + nom au-dessus — structure réf.
    return Padding(
      padding: EdgeInsets.symmetric(vertical: vPad),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Largeur réservée pour aligner les bulles du même fil.
            SizedBox(
              width: avatarSize,
              child: showAvatar
                  ? Align(
                      alignment: Alignment.bottomCenter,
                      child: GestureDetector(
                        onTap: onAvatarTap,
                        child: _PeerAvatar(
                          size: avatarSize,
                          url: senderAvatarUrl,
                          name: senderName ?? '',
                        ),
                      ),
                    )
                  : null,
            ),
            SizedBox(width: avatarGap),
            Flexible(
              child: _BubbleColumn(
                mine: false,
                maxBubbleW: maxBubbleW,
                showTail: showTail,
                showTime: showTime,
                showSenderName: showSenderName &&
                    (senderName != null && senderName!.trim().isNotEmpty),
                senderName: senderName,
                message: message,
                onLongPress: onLongPress,
                onRetry: onRetry,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeerAvatar extends StatelessWidget {
  const _PeerAvatar({
    required this.size,
    required this.url,
    required this.name,
  });

  final double size;
  final String? url;
  final String name;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withOpacity(0.22),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.28),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: url != null && url!.isNotEmpty
            ? Image.network(
                url!,
                fit: BoxFit.cover,
                cacheWidth: (size * 2).round().clamp(64, 128),
                errorBuilder: (_, __, ___) =>
                    _InitialFallback(initial: initial, size: size),
              )
            : _InitialFallback(initial: initial, size: size),
      ),
    );
  }
}

class _InitialFallback extends StatelessWidget {
  const _InitialFallback({required this.initial, required this.size});

  final String initial;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF2A3340),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            color: FunetColors.white,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.38,
          ),
        ),
      ),
    );
  }
}

class _BubbleColumn extends StatelessWidget {
  const _BubbleColumn({
    required this.mine,
    required this.maxBubbleW,
    required this.showTail,
    required this.showTime,
    required this.showSenderName,
    required this.senderName,
    required this.message,
    this.onLongPress,
    this.onRetry,
  });

  final bool mine;
  final double maxBubbleW;
  final bool showTail;
  final bool showTime;
  final bool showSenderName;
  final String? senderName;
  final FunetChatMessage message;
  final VoidCallback? onLongPress;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FunetBackgroundStore.instance,
      builder: (context, _) {
        final palette = FunetFlowBubble.paletteFor(
          mine: mine,
          luminance: FunetFlowBubble.chatBackdropLuminance(),
        );
        final fill = palette.fill;
        final textColor = palette.text;
        final borderColor = palette.border;

        return Semantics(
          label: mine ? 'Message envoyé' : 'Message reçu',
          child: GestureDetector(
            onLongPress: onLongPress,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxBubbleW),
              child: Column(
                crossAxisAlignment:
                    mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (showSenderName && senderName != null)
                    Padding(
                      padding: EdgeInsets.only(
                        left: mine ? 0 : FunetChatBubbleClipper.tipInset + 4,
                        bottom: 3,
                      ),
                      child: Text(
                        senderName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          height: 1.1,
                          color: Colors.white.withOpacity(0.82),
                          letterSpacing: 0.15,
                          shadows: const [
                            Shadow(
                              color: Color(0x99000000),
                              blurRadius: 6,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (message.replyPreview != null)
                    _ReplyQuote(
                      author: message.replyAuthor ?? '',
                      preview: message.replyPreview!,
                      mine: mine,
                    ),
                  // Surface vitrée premium — flou léger (perf scroll) + lisibilité.
                  RepaintBoundary(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color:
                                Colors.black.withOpacity(mine ? 0.16 : 0.12),
                            blurRadius: 12,
                            spreadRadius: -2,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipPath(
                        clipper: FunetChatBubbleClipper(
                          isMine: mine,
                          showTail: showTail,
                          radius: 20,
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: fill,
                              border: Border.all(
                                color: borderColor,
                                width: 0.8,
                              ),
                            ),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                showTail && !mine
                                    ? FunetChatBubbleClipper.tipInset + 12
                                    : 14,
                                11,
                                showTail && mine
                                    ? FunetChatBubbleClipper.tipInset + 12
                                    : 14,
                                12,
                              ),
                              child: DefaultTextStyle(
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 15.5,
                                  height: 1.38,
                                  letterSpacing: 0.05,
                                  fontWeight: FontWeight.w400,
                                  shadows: mine
                                      ? const [
                                          Shadow(
                                            color: Color(0x55000000),
                                            blurRadius: 3,
                                            offset: Offset(0, 0.5),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: message.type == FunetMessageType.voice
                                    ? FunetVoicePlayer(
                                        duration: message.audioDuration,
                                        darkText: !mine,
                                        compact: true,
                                        seed: message.id.hashCode,
                                        transcript: message.transcript,
                                        showUnreadDot: !mine,
                                        initialListened: mine,
                                      )
                                    : message.type == FunetMessageType.image ||
                                            message.type ==
                                                FunetMessageType.video
                                        ? _MediaBody(
                                            message: message, darkText: !mine)
                                        : Text(message.text),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Hiérarchie : contenu → heure / statut → réactions.
                  if (showTime || message.status == FunetMessageStatus.failed)
                    Padding(
                      padding: EdgeInsets.only(
                        top: 4,
                        bottom: 1,
                        left: mine ? 0 : 6,
                        right: mine ? 6 : 0,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (showTime)
                            Text(
                              _fmt(message.sentAt),
                              style: FunetTypography.labelSmall(
                                color: Colors.white.withOpacity(0.55),
                              ).copyWith(
                                shadows: const [
                                  Shadow(
                                    color: Color(0x88000000),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          if (mine) ...[
                            const SizedBox(width: 4),
                            _StatusIcon(status: message.status),
                          ],
                          if (message.isEdited)
                            Text(
                              ' · modifié',
                              style: FunetTypography.labelSmall(
                                color: Colors.white.withOpacity(0.45),
                              ),
                            ),
                          if (message.status == FunetMessageStatus.failed) ...[
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: onRetry,
                              child: Text(
                                'Message non envoyé · Réessayer',
                                style: FunetTypography.labelSmall(
                                  color: FunetColorRoles.destructiveAction,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  if (message.reactions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          for (final e in message.reactions.entries)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.38),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.08),
                                ),
                              ),
                              child: Text(
                                '${e.key} ${e.value}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  height: 1.1,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

String _fmt(DateTime t) {
  final h = t.hour.toString().padLeft(2, '0');
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

class _MediaBody extends StatelessWidget {
  const _MediaBody({required this.message, required this.darkText});

  final FunetChatMessage message;
  final bool darkText;

  @override
  Widget build(BuildContext context) {
    final isVideo = message.type == FunetMessageType.video;
    final muted = darkText ? Colors.black54 : Colors.white70;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 220,
            height: 140,
            color: Colors.black26,
            alignment: Alignment.center,
            child: FunetIcon(
              isVideo ? FunetSymbols.playCircle : FunetSymbols.image,
              size: 36,
              color: muted,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          message.text,
          style: TextStyle(color: muted, fontSize: 12),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

class _ReplyQuote extends StatelessWidget {
  const _ReplyQuote({
    required this.author,
    required this.preview,
    required this.mine,
  });

  final String author;
  final String preview;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.28),
        borderRadius: BorderRadius.circular(12),
        border: const Border(
          left: BorderSide(
            color: FunetColorRoles.activeNavBorder,
            width: 3,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            author,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: FunetColorRoles.activeNavBorder,
            ),
          ),
          Text(
            preview,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withOpacity(0.75),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.status});
  final FunetMessageStatus status;

  @override
  Widget build(BuildContext context) {
    final muted = Colors.white.withOpacity(0.55);
    switch (status) {
      case FunetMessageStatus.sending:
      case FunetMessageStatus.preparing:
        return Transform.scale(
          scale: 0.65,
          child: FunetLoader.compact(color: muted),
        );
      case FunetMessageStatus.sent:
        return FunetIcon(FunetSymbols.check, size: 14, color: muted);
      case FunetMessageStatus.delivered:
        return FunetIcon(FunetSymbols.checkCircle, size: 14, color: muted);
      case FunetMessageStatus.read:
        return const FunetIcon(
          FunetSymbols.checkCircle,
          size: 14,
          color: FunetColorRoles.activeNavBorder,
        );
      case FunetMessageStatus.failed:
        return const FunetIcon(
          FunetSymbols.error,
          size: 14,
          color: FunetColorRoles.destructiveAction,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

Future<String?> showFunetMessageReactionBar(BuildContext context) {
  const reactions = ['❤️', '😂', '😮', '😢', '👍', '🔥'];
  return showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return SafeArea(
        child: Center(
          child: Material(
            color: FunetColorRoles.neutralSurfaceStrong,
            borderRadius: BorderRadius.circular(28),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final r in reactions)
                    Semantics(
                      button: true,
                      label: 'Réaction $r',
                      child: IconButton(
                        tooltip: r,
                        onPressed: () => Navigator.pop(ctx, r),
                        icon: Text(r, style: const TextStyle(fontSize: 22)),
                      ),
                    ),
                  IconButton(
                    tooltip: 'Plus',
                    onPressed: () => Navigator.pop(ctx, 'plus'),
                    icon: const FunetIcon(FunetSymbols.add),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Apparition discrète d’un nouveau message (150–200 ms).
class FunetSendAppear extends StatelessWidget {
  const FunetSendAppear({super.key, required this.child, this.animate = true});

  final Widget child;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    if (!animate || FunetMotion.reduce(context)) return child;
    const mineSlide = 10.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: FunetMotion.duration(context, FunetMotion.appear),
      curve: FunetMotion.curve(context),
      builder: (context, t, c) {
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, (1 - t) * mineSlide),
            child: c,
          ),
        );
      },
      child: child,
    );
  }
}

Widget funetInvitationVoicePreview({
  required String author,
  required String avatar,
  required String transcript,
  required Duration duration,
}) {
  return FunetVoiceCommentTile(
    author: author,
    avatarUrl: avatar,
    transcript: transcript,
    duration: duration,
  );
}
