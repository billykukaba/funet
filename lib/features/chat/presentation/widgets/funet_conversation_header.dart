import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/widgets/funet_profile_ring.dart';
import 'package:funet/features/chat/theme/funet_conversation_themes.dart';

/// ===============================================================
/// FUNET — CONVERSATION HEADER
/// ===============================================================
///
/// Header officiel d'une conversation FUNET.
///
/// États :
///
/// 1. RECENT / EXPANDED — profil centré, grand avatar, nom dessous
/// 2. OLDER / COMPACT — petit profil à gauche du retour, nom à côté
///
/// La transition est pilotée par la distance au bas du scroll
/// (messages récents = bas de liste).
///
/// Verre dépoli : flou localisé sous l’en-tête uniquement, pour laisser
/// les messages défiler derrière le profil sans nuire à la lisibilité.
///
/// IMPORTANT :
/// Ce composant ne modifie PAS les bulles de messages.
/// ===============================================================
class FunetConversationHeader extends StatefulWidget {
  const FunetConversationHeader({
    super.key,
    required this.scrollController,
    required this.avatar,
    required this.name,
    this.subtitle,
    this.isOnline = false,
    this.onBack,
    this.onSettings,
    this.onVideoCall,
    this.onAudioCall,
    this.onEphemeralMessages,
    this.onChangeTheme,
    this.onSearch,
    this.onBlock,
    this.onReport,
    this.onDeleteConversation,
    this.onProfile,
  });

  /// Hauteur lorsque l’utilisateur est près des messages récents.
  static const double expandedHeight = 138;

  /// Hauteur lorsque l’utilisateur consulte l’historique.
  static const double compactHeight = 72;

  /// Distance de scroll pour passer d’expanded à compact.
  static const double collapseDistance = 150;

  final ScrollController scrollController;

  final ImageProvider avatar;

  final String name;

  final String? subtitle;

  final bool isOnline;

  final VoidCallback? onBack;

  final VoidCallback? onSettings;

  final VoidCallback? onVideoCall;

  final VoidCallback? onAudioCall;

  final VoidCallback? onEphemeralMessages;

  final VoidCallback? onChangeTheme;

  final VoidCallback? onSearch;

  final VoidCallback? onBlock;

  final VoidCallback? onReport;

  final VoidCallback? onDeleteConversation;

  final VoidCallback? onProfile;

  @override
  State<FunetConversationHeader> createState() =>
      _FunetConversationHeaderState();
}

class _FunetConversationHeaderState extends State<FunetConversationHeader> {
  /// Distance depuis le bas (messages récents) → compact.
  double _fromBottom = 0;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onScroll());
  }

  @override
  void didUpdateWidget(covariant FunetConversationHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_onScroll);
      widget.scrollController.addListener(_onScroll);
    }
  }

  void _onScroll() {
    if (!mounted) return;
    if (!widget.scrollController.hasClients) return;

    final pos = widget.scrollController.position;
    // Liste Chat : récents en bas → expanded près du bas.
    final fromBottom = (pos.maxScrollExtent - pos.pixels)
        .clamp(0.0, FunetConversationHeader.collapseDistance);

    if ((fromBottom - _fromBottom).abs() < 0.5) return;
    setState(() => _fromBottom = fromBottom);
  }

  double get _progress {
    return Curves.easeOutCubic.transform(
      (_fromBottom / FunetConversationHeader.collapseDistance).clamp(0.0, 1.0),
    );
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    final height = FunetConversationHeader.expandedHeight -
        ((FunetConversationHeader.expandedHeight -
                FunetConversationHeader.compactHeight) *
            progress);

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          const _FunetConversationHeaderGlass(),
          _buildBackButton(),
          _buildProfile(progress),
          _buildSettingsButton(),
        ],
      ),
    );
  }

  Widget _buildBackButton() {
    return Positioned(
      left: 14,
      top: 12,
      child: _FunetConversationCapsuleButton(
        icon: Icons.chevron_left_rounded,
        onTap: widget.onBack,
        size: 42,
        semanticLabel: 'Retour',
      ),
    );
  }

  Widget _buildProfile(double progress) {
    final avatarPhoto = 72 - (32 * progress);
    final ringOuter = avatarPhoto + 8;
    final expandedTop = 34 - (22 * progress);

    final expandedCenterX = MediaQuery.sizeOf(context).width / 2;
    const compactLeft = 64.0;

    final left = Tween<double>(
      begin: expandedCenterX - ringOuter / 2,
      end: compactLeft,
    ).transform(progress);

    final underNameOpacity = (1.0 - progress / 0.75).clamp(0.0, 1.0);
    final sideNameOpacity = progress;

    return Positioned(
      left: left,
      top: expandedTop,
      child: GestureDetector(
        onTap: widget.onProfile,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FunetProfileRing(
                  size: ringOuter,
                  strokeWidth: 2.7,
                  state: FunetProfileRingState.profile,
                  online: widget.isOnline,
                  child: Image(
                    image: widget.avatar,
                    fit: BoxFit.cover,
                    width: avatarPhoto,
                    height: avatarPhoto,
                    errorBuilder: (_, __, ___) => ColoredBox(
                      color: FunetColorRoles.neutralSurface,
                      child: SizedBox(
                        width: avatarPhoto,
                        height: avatarPhoto,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: progress * 10),
                if (sideNameOpacity > 0.05)
                  Opacity(
                    opacity: sideNameOpacity,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth:
                            (MediaQuery.sizeOf(context).width - 160).clamp(
                          80.0,
                          220.0,
                        ),
                      ),
                      child: Text(
                        widget.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: FunetColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (underNameOpacity > 0.05) ...[
              SizedBox(height: 6 * underNameOpacity),
              Opacity(
                opacity: underNameOpacity,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.55,
                  ),
                  child: Column(
                    children: [
                      Text(
                        widget.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: FunetColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (widget.subtitle != null && widget.subtitle!.isNotEmpty)
                        Text(
                          widget.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: FunetColors.textSecondary
                                .withValues(alpha: 0.9),
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsButton() {
    return Positioned(
      right: 14,
      top: 12,
      child: _FunetConversationCapsuleButton(
        icon: Icons.more_horiz_rounded,
        onTap: () {
          widget.onSettings?.call();
          _openConversationSettings(context);
        },
        size: 42,
        semanticLabel: 'Paramètres de la conversation',
      ),
    );
  }

  void _openConversationSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return FunetConversationSettingsSheet(
          name: widget.name,
          onVideoCall: widget.onVideoCall,
          onAudioCall: widget.onAudioCall,
          onEphemeralMessages: widget.onEphemeralMessages,
          onChangeTheme: widget.onChangeTheme,
          onSearch: widget.onSearch,
          onProfile: widget.onProfile,
          onBlock: widget.onBlock,
          onReport: widget.onReport,
          onDeleteConversation: widget.onDeleteConversation,
        );
      },
    );
  }
}

/// ===============================================================
/// VERRE DÉPOLI (zone header uniquement)
/// ===============================================================

class _FunetConversationHeaderGlass extends StatelessWidget {
  const _FunetConversationHeaderGlass();

  /// Flou modéré — lisible, sans coût excessif.
  static const double blurSigma = 14;

  @override
  Widget build(BuildContext context) {
    final themeBg = FunetActiveConversationTheme.maybeOf(context)?.background ??
        FunetColors.surface;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: blurSigma,
          sigmaY: blurSigma,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                themeBg.withValues(alpha: 0.82),
                themeBg.withValues(alpha: 0.55),
                themeBg.withValues(alpha: 0.16),
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

/// ===============================================================
/// BOUTON CAPSULE
/// ===============================================================

class _FunetConversationCapsuleButton extends StatelessWidget {
  const _FunetConversationCapsuleButton({
    required this.icon,
    required this.onTap,
    required this.size,
    this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: FunetColors.textPrimary.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(size / 2),
        child: InkWell(
          borderRadius: BorderRadius.circular(size / 2),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              icon,
              color: const Color(0xFF17202A),
              size: 25,
            ),
          ),
        ),
      ),
    );
  }
}

/// ===============================================================
/// SETTINGS SHEET (public pour tests)
/// ===============================================================

class FunetConversationSettingsSheet extends StatelessWidget {
  const FunetConversationSettingsSheet({
    super.key,
    required this.name,
    this.onVideoCall,
    this.onAudioCall,
    this.onEphemeralMessages,
    this.onChangeTheme,
    this.onSearch,
    this.onProfile,
    this.onBlock,
    this.onReport,
    this.onDeleteConversation,
  });

  final String name;

  final VoidCallback? onVideoCall;
  final VoidCallback? onAudioCall;
  final VoidCallback? onEphemeralMessages;
  final VoidCallback? onChangeTheme;
  final VoidCallback? onSearch;
  final VoidCallback? onProfile;
  final VoidCallback? onBlock;
  final VoidCallback? onReport;
  final VoidCallback? onDeleteConversation;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        decoration: BoxDecoration(
          color: FunetColors.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: FunetColors.primarySoft,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
            Container(
              width: 42,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: FunetColors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            if (onVideoCall != null)
              _ConversationAction(
                icon: Icons.videocam_outlined,
                title: 'Appel vidéo',
                onTap: onVideoCall,
              ),
            if (onAudioCall != null)
              _ConversationAction(
                icon: Icons.call_outlined,
                title: 'Appel audio',
                onTap: onAudioCall,
              ),
            if (onEphemeralMessages != null)
              _ConversationAction(
                icon: Icons.timer_outlined,
                title: 'Messages éphémères',
                onTap: onEphemeralMessages,
              ),
            if (onChangeTheme != null)
              _ConversationAction(
                icon: Icons.palette_outlined,
                title: 'Modifier le thème',
                onTap: onChangeTheme,
              ),
            if (onSearch != null)
              _ConversationAction(
                icon: Icons.search_rounded,
                title: 'Rechercher',
                onTap: onSearch,
              ),
            if (onProfile != null)
              _ConversationAction(
                icon: Icons.person_outline_rounded,
                title: 'Voir le profil',
                onTap: onProfile,
              ),
            if (onBlock != null ||
                onReport != null ||
                onDeleteConversation != null)
              const Divider(color: FunetColors.primarySoft),
            if (onBlock != null)
              _ConversationAction(
                icon: Icons.block_outlined,
                title: 'Bloquer',
                destructive: true,
                onTap: onBlock,
              ),
            if (onReport != null)
              _ConversationAction(
                icon: Icons.flag_outlined,
                title: 'Signaler',
                destructive: true,
                onTap: onReport,
              ),
            if (onDeleteConversation != null)
              _ConversationAction(
                icon: Icons.delete_outline_rounded,
                title: 'Supprimer la discussion',
                destructive: true,
                onTap: onDeleteConversation,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConversationAction extends StatelessWidget {
  const _ConversationAction({
    required this.icon,
    required this.title,
    this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(
          icon,
          color: destructive
              ? FunetColors.error
              : const Color(0xFFEAF5FF),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: destructive ? FunetColors.error : FunetColors.white,
            fontSize: 15,
          ),
        ),
        onTap: () {
          Navigator.of(context).pop();
          onTap?.call();
        },
      ),
    );
  }
}

/// ===============================================================
/// FADE VIEWPORT — opacité d'affichage uniquement
/// ===============================================================
///
/// Les messages qui entrent par le haut du viewport s'affichent
/// progressivement. La bulle elle-même n'est pas modifiée.
class FunetConversationMessageFade extends StatefulWidget {
  const FunetConversationMessageFade({
    super.key,
    required this.child,
    this.fadeExtent = 56,
  });

  final Widget child;
  final double fadeExtent;

  @override
  State<FunetConversationMessageFade> createState() =>
      _FunetConversationMessageFadeState();
}

class _FunetConversationMessageFadeState
    extends State<FunetConversationMessageFade> {
  double _opacity = 1;
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pos = Scrollable.maybeOf(context)?.position;
    if (pos != _position) {
      _position?.removeListener(_update);
      _position = pos;
      _position?.addListener(_update);
      WidgetsBinding.instance.addPostFrameCallback((_) => _update());
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_update);
    super.dispose();
  }

  void _update() {
    if (!mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null || _position == null) return;

    final reveal = viewport.getOffsetToReveal(box, 0.0);
    final topInViewport = reveal.offset - _position!.pixels;

    double next;
    if (topInViewport >= 0) {
      next = 1.0;
    } else if (topInViewport <= -widget.fadeExtent) {
      next = 0.2;
    } else {
      next = (1.0 - (-topInViewport / widget.fadeExtent) * 0.8)
          .clamp(0.2, 1.0);
    }

    if ((next - _opacity).abs() > 0.02) {
      setState(() => _opacity = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: _opacity,
      child: widget.child,
    );
  }
}
