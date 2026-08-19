import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:funet/core/chat/effects/funet_chat_effect_overlay.dart';
import 'package:funet/core/chat/themes/funet_bubble_palette.dart';
import 'package:funet/core/chat/themes/funet_chat_theme.dart';
import 'package:funet/core/chat/themes/funet_chat_theme_store.dart';
import 'package:funet/core/messaging/funet_chat_message.dart';
import 'package:funet/core/messaging/messaging_models.dart';
import 'package:funet/core/theme/funet_background_store.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_messaging_tokens.dart';
import 'package:funet/core/theme/funet_typography.dart';
import 'package:funet/core/widgets/funet_chat_bubble_border.dart';
import 'package:funet/core/widgets/funet_voice_comment_tile.dart';
import 'package:funet/core/widgets/funet_voice_player.dart';

/// Bulle officielle FUNET — messagerie premium.
///
/// Reçu : avatar gauche + bulle claire avec **pointe**.
/// Envoyé : bulle bleue arrondie à droite.
/// Thèmes conversationnels appliqués via [FunetChatThemeStore].
class FunetFlowBubble extends StatelessWidget {
  const FunetFlowBubble({
    super.key,
    required this.message,
    this.showTail = false,
    this.showTime = true,
    this.showAvatar = true,
    this.showSenderName = true,
    this.groupPosition = MessageGroupPosition.single,
    this.senderName,
    this.senderAvatarUrl,
    this.senderOnline = false,
    this.onLongPress,
    this.onRetry,
    this.onAvatarTap,
  });

  final FunetChatMessage message;

  /// Conservé pour compat API — queue visuelle = coin asymétrique discret.
  final bool showTail;
  final bool showTime;
  final bool showAvatar;
  final bool showSenderName;
  final MessageGroupPosition groupPosition;
  final String? senderName;
  final String? senderAvatarUrl;
  final bool senderOnline;
  final VoidCallback? onLongPress;
  final VoidCallback? onRetry;
  final VoidCallback? onAvatarTap;

  static FunetChatTheme activeTheme([String? conversationId]) =>
      FunetChatThemeStore.instance.themeForConversation(conversationId);

  static double chatBackdropLuminance([String? conversationId]) {
    return activeTheme(conversationId).bubble.backdropLuminance;
  }

  /// Palette translucide adaptée au thème — influence d’ambiance lente.
  static FunetBubblePalette dynamicPalette({
    required bool mine,
    String? conversationId,
  }) {
    final store = FunetChatThemeStore.instance;
    final theme = activeTheme(conversationId);
    final blend = funetAmbientBlendFor(theme, store.ambientPhase);

    var palette = FunetBubblePalette.resolve(
      theme: theme,
      mine: mine,
      ambientBlend: blend,
    );

    // Transition thème : lerp lent vers le nouveau.
    final prevId = store.previousId;
    final t = store.transitionT;
    if (prevId != null && t < 1) {
      final prev = FunetBubblePalette.resolve(
        theme: FunetChatTheme.byId(prevId),
        mine: mine,
        ambientBlend: blend,
      );
      palette = FunetBubblePalette.lerp(prev, palette, Curves.easeOutCubic.transform(t));
    }
    return palette;
  }

  /// Palette translucide adaptée au thème animé actif — jamais opaque.
  static ({Color fill, Color border, Color text}) paletteFor({
    required bool mine,
    required double luminance,
    String? conversationId,
  }) {
    final p = dynamicPalette(mine: mine, conversationId: conversationId);
    return (fill: p.fill, border: p.border, text: p.text);
  }

  /// Couleurs d’atmosphère du thème (même environnement pour tout le fil).
  static List<Color> atmosphereColors({
    required bool mine,
    required double luminance,
    String? conversationId,
  }) {
    final atm = activeTheme(conversationId).bubble.atmosphere;
    if (mine) return atm;
    // Reçus : même famille, un peu plus claire.
    return [
      for (final c in atm) Color.lerp(c, Colors.white, 0.22)!,
    ];
  }

  /// Rayons selon position dans le groupe (+ soft près de l’avatar).
  static BorderRadius bubbleRadius({
    required bool mine,
    required MessageGroupPosition position,
    required bool nearAvatarSoft,
  }) {
    const main = FunetMessagingTokens.bubbleRadius;
    const stacked = FunetMessagingTokens.bubbleRadiusStacked;
    const soft = FunetMessagingTokens.bubbleRadiusNearAvatar;

    double tl;
    double tr;
    double br;
    double bl;

    switch (position) {
      case MessageGroupPosition.single:
        tl = main;
        tr = main;
        br = main;
        bl = main;
      case MessageGroupPosition.first:
        tl = main;
        tr = main;
        br = stacked;
        bl = stacked;
      case MessageGroupPosition.middle:
        tl = stacked;
        tr = stacked;
        br = stacked;
        bl = stacked;
      case MessageGroupPosition.last:
        tl = stacked;
        tr = stacked;
        br = main;
        bl = main;
    }

    // Coin près de l’avatar (haut du premier / single).
    if (nearAvatarSoft) {
      if (mine) {
        tr = soft;
      } else {
        tl = soft;
      }
    }

    return BorderRadius.only(
      topLeft: Radius.circular(tl),
      topRight: Radius.circular(tr),
      bottomRight: Radius.circular(br),
      bottomLeft: Radius.circular(bl),
    );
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
    final compact = size.width < 600;
    final wide = size.width >= 900;

    final avatarSize = compact ? 36.0 : (wide ? 42.0 : 38.0);
    final maxFrac = compact ? 0.78 : (wide ? 0.56 : 0.66);
    final maxBubbleW =
        (size.width * maxFrac).clamp(168.0, wide ? 480.0 : 400.0);

    return Padding(
      padding: const EdgeInsets.only(top: 0, bottom: 0),
      child: Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxBubbleW + avatarSize * 0.5),
          child: _SideOverlapBubbleLayout(
            mine: mine,
            maxBubbleW: maxBubbleW,
            avatarSize: avatarSize,
            showAvatar: showAvatar,
            showSenderName: showSenderName &&
                (senderName != null && senderName!.trim().isNotEmpty),
            showTime: showTime,
            groupPosition: groupPosition,
            senderName: senderName,
            senderAvatarUrl: senderAvatarUrl,
            senderOnline: senderOnline,
            message: message,
            onLongPress: onLongPress,
            onRetry: onRetry,
            onAvatarTap: onAvatarTap,
          ),
        ),
      ),
    );
  }
}

/// Layout type messagerie : avatar à côté · bulle avec pointe (reçu) / capsule (envoyé).
class _SideOverlapBubbleLayout extends StatelessWidget {
  const _SideOverlapBubbleLayout({
    required this.mine,
    required this.maxBubbleW,
    required this.avatarSize,
    required this.showAvatar,
    required this.showSenderName,
    required this.showTime,
    required this.groupPosition,
    required this.senderName,
    required this.senderAvatarUrl,
    required this.senderOnline,
    required this.message,
    this.onLongPress,
    this.onRetry,
    this.onAvatarTap,
  });

  final bool mine;
  final double maxBubbleW;
  final double avatarSize;
  final bool showAvatar;
  final bool showSenderName;
  final bool showTime;
  final MessageGroupPosition groupPosition;
  final String? senderName;
  final String? senderAvatarUrl;
  final bool senderOnline;
  final FunetChatMessage message;
  final VoidCallback? onLongPress;
  final VoidCallback? onRetry;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        FunetBackgroundStore.instance,
        FunetChatThemeStore.instance,
      ]),
      builder: (context, _) {
        final luminance = FunetFlowBubble.chatBackdropLuminance();
        final dyn = FunetFlowBubble.dynamicPalette(mine: mine);
        final metaColor = luminance > 0.42
            ? const Color(0xFF0A0A0A)
            : Colors.white.withOpacity(0.60);
        final timeColor = luminance > 0.42
            ? Colors.black.withOpacity(0.52)
            : Colors.white.withOpacity(0.58);

        final showTail = groupPosition == MessageGroupPosition.single ||
            groupPosition == MessageGroupPosition.last;

        final bubble = _GlassBubble(
          mine: mine,
          maxBubbleW: maxBubbleW,
          palette: dyn,
          luminance: luminance,
          groupPosition: groupPosition,
          showTail: showTail,
          message: message,
        );

        final nameAndBubble = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showSenderName &&
                !mine &&
                senderName != null &&
                senderName!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 2),
                child: Text(
                  senderName!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: metaColor,
                  ),
                ),
              ),
            bubble,
          ],
        );

        final metaRow = (showTime ||
                message.status == FunetMessageStatus.failed ||
                (mine &&
                    (message.status == FunetMessageStatus.sent ||
                        message.status == FunetMessageStatus.delivered ||
                        message.status == FunetMessageStatus.read ||
                        message.status == FunetMessageStatus.sending)))
            ? Padding(
                padding: EdgeInsets.only(
                  top: 5,
                  left: mine ? 0 : (showAvatar ? 4 : 0),
                  right: mine ? 4 : 0,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (showTime)
                      Text(
                        _fmt(message.sentAt),
                        style: FunetTypography.labelSmall(
                          color: timeColor,
                        ).copyWith(fontWeight: FontWeight.w500),
                      ),
                    if (mine) ...[
                      if (showTime) const SizedBox(width: 6),
                      _DeliveryLabel(
                        status: message.status,
                        muted: timeColor,
                        onRetry: onRetry,
                      ),
                    ],
                    if (message.isEdited)
                      Text(
                        ' · modifié',
                        style: FunetTypography.labelSmall(
                          color: timeColor.withOpacity(0.75),
                        ),
                      ),
                  ],
                ),
              )
            : null;

        final reactions = message.reactions.isNotEmpty
            ? Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  alignment: mine ? WrapAlignment.end : WrapAlignment.start,
                  children: [
                    for (final e in message.reactions.entries)
                      FunetChatReactionBurst(
                        key: ValueKey('${message.id}-${e.key}-${e.value}'),
                        emoji: e.key,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: luminance > 0.42
                                ? Colors.white.withOpacity(0.42)
                                : Colors.black.withOpacity(0.28),
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: Colors.white.withOpacity(
                                luminance > 0.42 ? 0.35 : 0.12,
                              ),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.06),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Text(
                            '${e.key} ${e.value}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              )
            : null;

        Widget body;
        if (mine) {
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const SizedBox(width: 40),
                  Flexible(child: bubble),
                  if (showAvatar) ...[
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: onAvatarTap,
                      child: _OverlappingAvatar(
                        size: avatarSize * 0.85,
                        url: senderAvatarUrl,
                        name: senderName ?? '',
                        online: senderOnline,
                      ),
                    ),
                  ],
                ],
              ),
              if (metaRow != null) metaRow,
              if (reactions != null) reactions,
            ],
          );
        } else {
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (showAvatar) ...[
                    GestureDetector(
                      onTap: onAvatarTap,
                      child: _OverlappingAvatar(
                        size: avatarSize * 0.85,
                        url: senderAvatarUrl,
                        name: senderName ?? '',
                        online: senderOnline,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Flexible(child: nameAndBubble),
                  const SizedBox(width: 40),
                ],
              ),
              if (metaRow != null)
                Padding(
                  padding: EdgeInsets.only(
                    left: showAvatar ? avatarSize * 0.85 + 4 : 0,
                  ),
                  child: metaRow,
                ),
              if (reactions != null)
                Padding(
                  padding: EdgeInsets.only(
                    left: showAvatar ? avatarSize * 0.85 + 4 : 0,
                  ),
                  child: reactions,
                ),
            ],
          );
        }

        return Semantics(
          label: mine ? 'Message envoyé' : 'Message reçu',
          child: GestureDetector(
            onLongPress: onLongPress,
            child: body,
          ),
        );
      },
    );
  }
}

/// Bulle message — surface translucide premium (verre léger + ambiance).
class _GlassBubble extends StatelessWidget {
  const _GlassBubble({
    required this.mine,
    required this.maxBubbleW,
    required this.palette,
    required this.luminance,
    required this.groupPosition,
    required this.showTail,
    required this.message,
  });

  final bool mine;
  final double maxBubbleW;
  final FunetBubblePalette palette;
  final double luminance;
  final MessageGroupPosition groupPosition;
  final bool showTail;
  final FunetChatMessage message;

  @override
  Widget build(BuildContext context) {
    final hasReply =
        message.replyPreview != null && message.replyPreview!.trim().isNotEmpty;
    final isMedia = message.type == FunetMessageType.image ||
        message.type == FunetMessageType.video;
    final isVoice = message.type == FunetMessageType.voice;
    final preferWide = isMedia || isVoice || hasReply;

    final tipInset = mine ? 0.0 : FunetChatBubbleClipper.receivedTipInset;
    final leftPad = mine ? 16.0 : 16.0 + tipInset;
    final rightPad = 16.0;
    final vPad = 10.0;

    final nearAvatarSoft = !mine &&
        (groupPosition == MessageGroupPosition.single ||
            groupPosition == MessageGroupPosition.first);
    final radii = FunetFlowBubble.bubbleRadius(
      mine: mine,
      position: groupPosition,
      nearAvatarSoft: nearAvatarSoft,
    );

    final stacked = groupPosition == MessageGroupPosition.middle ||
        groupPosition == MessageGroupPosition.first;
    final shadows = stacked
        ? <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 5,
              offset: const Offset(0, 1.5),
            ),
          ]
        : [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 10,
              spreadRadius: -3,
              offset: const Offset(0, 3),
            ),
          ];

    final clipper = FunetChatBubbleClipper(
      isMine: mine,
      showTail: showTail,
      borderRadius: radii,
    );

    final reduce = FunetMotion.reduce(context);
    // Blur discret — sigma plus bas sur Web pour rester fluide.
    final sigma = reduce ? 0.0 : (kIsWeb ? 2.8 : 4.2);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxBubbleW,
        minWidth:
            preferWide ? (maxBubbleW * 0.72).clamp(160.0, maxBubbleW) : 0,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(boxShadow: shadows),
        child: ClipPath(
          clipper: clipper,
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              if (sigma > 0)
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                    child: const ColoredBox(color: Color(0x08FFFFFF)),
                  ),
                ),
              // 2. Remplissage translucide teinté.
              Positioned.fill(child: ColoredBox(color: palette.fill)),
              // 3. Scrim lisibilité local.
              Positioned.fill(child: ColoredBox(color: palette.scrim)),
              // 4. Wash d’atmosphère ancré viewport.
              Positioned.fill(
                child: _ViewportAtmosphereWash(
                  mine: mine,
                  luminance: luminance,
                ),
              ),
              // 5. Sheen + liseré lumineux discret.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: palette.border,
                      width: FunetMessagingTokens.bubbleOutlineWidth,
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        palette.sheenTop,
                        Colors.transparent,
                        palette.sheenBottom,
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                ),
              ),
              // 6. Rim highlight très fin (haut).
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 1.1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        palette.rimHighlight.withOpacity(0),
                        palette.rimHighlight,
                        palette.rimHighlight.withOpacity(0),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  leftPad,
                  vPad,
                  rightPad,
                  vPad,
                ),
                child: DefaultTextStyle(
                  style: FunetMessagingTokens.messageStyle(
                    color: palette.text,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final contentW = constraints.maxWidth;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (hasReply) ...[
                            _ReplyQuote(
                              author: message.replyAuthor ?? '',
                              preview: message.replyPreview!,
                              mine: mine,
                              maxWidth: contentW,
                              textColor: palette.text,
                            ),
                            const SizedBox(height: 10),
                          ],
                          _BubbleBody(
                            message: message,
                            mine: mine,
                            contentWidth: contentW,
                            textColor: palette.text,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Wash d’atmosphère : le shader est ancré au viewport, pas à chaque bulle.
/// Écoute le scroll pour recalculer sans BackdropFilter.
class _ViewportAtmosphereWash extends StatelessWidget {
  const _ViewportAtmosphereWash({
    required this.mine,
    required this.luminance,
  });

  final bool mine;
  final double luminance;

  @override
  Widget build(BuildContext context) {
    final colors = FunetFlowBubble.atmosphereColors(
      mine: mine,
      luminance: luminance,
    );
    final position = Scrollable.maybeOf(context)?.position;

    Widget wash() {
      return ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (bounds) {
          final box = context.findRenderObject() as RenderBox?;
          final screen = MediaQuery.sizeOf(context);
          final origin = (box != null && box.hasSize)
              ? box.localToGlobal(Offset.zero)
              : Offset.zero;
          return LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
            stops: const [0.0, 0.32, 0.68, 1.0],
          ).createShader(
            Rect.fromLTWH(
              -origin.dx,
              -origin.dy,
              screen.width,
              screen.height,
            ),
          );
        },
        child: const ColoredBox(color: Color(0x66FFFFFF)),
      );
    }

    if (position == null) return wash();
    return AnimatedBuilder(
      animation: position,
      builder: (context, _) => wash(),
    );
  }
}

class _BubbleBody extends StatelessWidget {
  const _BubbleBody({
    required this.message,
    required this.mine,
    required this.contentWidth,
    required this.textColor,
  });

  final FunetChatMessage message;
  final bool mine;
  final double contentWidth;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final darkText = textColor.computeLuminance() < 0.45;
    switch (message.type) {
      case FunetMessageType.voice:
        return SizedBox(
          width: contentWidth.isFinite ? contentWidth : null,
          child: FunetVoicePlayer(
            duration: message.audioDuration,
            darkText: darkText,
            compact: true,
            seed: message.id.hashCode,
            transcript: message.transcript,
            showUnreadDot: !mine,
            initialListened: mine,
          ),
        );
      case FunetMessageType.image:
      case FunetMessageType.video:
        return _MediaBody(
          message: message,
          darkText: darkText,
          maxWidth: contentWidth,
        );
      case FunetMessageType.file:
        return _FileBody(message: message, darkText: darkText);
      case FunetMessageType.link:
      case FunetMessageType.text:
      case FunetMessageType.system:
        return _BubbleText(text: message.text);
    }
  }
}

class _FileBody extends StatelessWidget {
  const _FileBody({required this.message, required this.darkText});

  final FunetChatMessage message;
  final bool darkText;

  @override
  Widget build(BuildContext context) {
    final muted = darkText ? Colors.black54 : Colors.white70;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FunetIcon(
          FunetSymbols.attachFile,
          size: 22,
          color: muted,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            _softBreakLongTokens(
              message.text.trim().isEmpty ? 'Document' : message.text,
            ),
            softWrap: true,
            overflow: TextOverflow.clip,
            style: TextStyle(color: muted, fontSize: 13.5, height: 1.3),
          ),
        ),
      ],
    );
  }
}

class _BubbleText extends StatelessWidget {
  const _BubbleText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style;
    final size = base.fontSize ?? FunetMessagingTokens.messageFontSize;
    final height = base.height ?? FunetMessagingTokens.messageLineHeight;
    return Text(
      funetSoftBreakLongTokens(text),
      softWrap: true,
      overflow: TextOverflow.clip,
      textWidthBasis: TextWidthBasis.parent,
      strutStyle: StrutStyle(
        fontSize: size,
        height: height,
        forceStrutHeight: false,
        leadingDistribution: TextLeadingDistribution.even,
        leading: 0.12,
      ),
    );
  }
}

/// Insère des espaces zero-width dans les tokens trop longs (URLs, etc.)
String funetSoftBreakLongTokens(String input, {int every = 18}) {
  if (input.isEmpty) return input;
  final buf = StringBuffer();
  for (final m in RegExp(r'\s+|\S+').allMatches(input)) {
    final raw = m.group(0)!;
    if (raw.trim().isEmpty) {
      buf.write(raw);
      continue;
    }
    if (raw.length <= every) {
      buf.write(raw);
      continue;
    }
    for (var i = 0; i < raw.length; i += every) {
      final end = (i + every < raw.length) ? i + every : raw.length;
      buf.write(raw.substring(i, end));
      if (end < raw.length) buf.write('\u200B');
    }
  }
  return buf.toString();
}

String _softBreakLongTokens(String input, {int every = 18}) =>
    funetSoftBreakLongTokens(input, every: every);

class _OverlappingAvatar extends StatelessWidget {
  const _OverlappingAvatar({
    required this.size,
    required this.url,
    required this.name,
    required this.online,
  });

  final double size;
  final String? url;
  final String name;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
    final ring = online
        ? FunetColorRoles.onlineState
        : Colors.white.withOpacity(0.55);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: ring,
          width: online ? 2.2 : 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.22),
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

String _fmt(DateTime t) {
  final h = t.hour.toString().padLeft(2, '0');
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

class _MediaBody extends StatelessWidget {
  const _MediaBody({
    required this.message,
    required this.darkText,
    required this.maxWidth,
  });

  final FunetChatMessage message;
  final bool darkText;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final isVideo = message.type == FunetMessageType.video;
    final muted = darkText ? Colors.black54 : Colors.white70;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: maxWidth.isFinite && maxWidth > 0 ? maxWidth : null,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: ColoredBox(
                color: Colors.black.withOpacity(0.22),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Center(
                      child: FunetIcon(
                        isVideo ? FunetSymbols.playCircle : FunetSymbols.image,
                        size: 40,
                        color: muted,
                      ),
                    ),
                    if (isVideo)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.35),
                            shape: BoxShape.circle,
                          ),
                          child: FunetIcon(
                            FunetSymbols.playArrow,
                            size: 22,
                            color: Colors.white.withOpacity(0.95),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (message.text.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            _softBreakLongTokens(message.text),
            softWrap: true,
            overflow: TextOverflow.clip,
            style: TextStyle(color: muted, fontSize: 12, height: 1.3),
          ),
        ],
      ],
    );
  }
}

class _ReplyQuote extends StatelessWidget {
  const _ReplyQuote({
    required this.author,
    required this.preview,
    required this.mine,
    required this.textColor,
    this.maxWidth,
  });

  final String author;
  final String preview;
  final bool mine;
  final Color textColor;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final muted = textColor.withOpacity(0.78);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth ?? double.infinity,
      ),
      child: Container(
        width: maxWidth != null && maxWidth!.isFinite ? maxWidth : null,
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.16),
          borderRadius: BorderRadius.circular(12),
          border: const Border(
            left: BorderSide(
              color: FunetColorRoles.activeNavBorder,
              width: 2.5,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: FunetColorRoles.activeNavBorder,
              ),
            ),
            Text(
              _softBreakLongTokens(preview),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              softWrap: true,
              style: TextStyle(
                fontSize: 12,
                height: 1.25,
                color: muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeliveryLabel extends StatelessWidget {
  const _DeliveryLabel({
    required this.status,
    required this.muted,
    this.onRetry,
  });

  final FunetMessageStatus status;
  final Color muted;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case FunetMessageStatus.sending:
      case FunetMessageStatus.preparing:
        return Text(
          'Envoi…',
          style: FunetTypography.labelSmall(
            color: muted.withOpacity(0.75),
          ).copyWith(fontSize: 11, fontWeight: FontWeight.w500),
        );
      case FunetMessageStatus.sent:
      case FunetMessageStatus.delivered:
      case FunetMessageStatus.read:
        return Text(
          'Envoyé',
          style: FunetTypography.labelSmall(
            color: muted.withOpacity(0.72),
          ).copyWith(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.2),
        );
      case FunetMessageStatus.failed:
        return GestureDetector(
          onTap: onRetry,
          behavior: HitTestBehavior.opaque,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Échec de l\'envoi',
                  style: FunetTypography.labelSmall(
                    color: muted.withOpacity(0.85),
                  ).copyWith(fontSize: 11, fontWeight: FontWeight.w500),
                ),
                TextSpan(
                  text: '  ·  Réessayer',
                  style: FunetTypography.labelSmall(
                    color: muted,
                  ).copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: muted.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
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

/// Apparition organique d’un nouveau message (pas un simple fade).
class FunetSendAppear extends StatelessWidget {
  const FunetSendAppear({super.key, required this.child, this.animate = true});

  final Widget child;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    if (!animate || FunetMotion.reduce(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: FunetMotion.duration(
        context,
        const Duration(milliseconds: 280),
      ),
      curve: Curves.easeOutCubic,
      builder: (context, t, c) {
        // Phase 1 (0–0.35) : transparence monte vite
        // Phase 2 (0.2–0.75) : légère montée + micro-expansion
        // Phase 3 : stabilisation
        final opacity = Curves.easeOut.transform((t / 0.38).clamp(0.0, 1.0));
        final lift = (1 - Curves.easeOutCubic.transform(t)) * 7.0;
        final expand = t < 0.55
            ? 0.965 + 0.045 * Curves.easeOut.transform(t / 0.55)
            : 1.01 - 0.01 * Curves.easeInOut.transform((t - 0.55) / 0.45);
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, lift),
            child: Transform.scale(
              scale: expand,
              alignment: Alignment.bottomCenter,
              child: c,
            ),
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
