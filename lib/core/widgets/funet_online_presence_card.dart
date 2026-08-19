import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:funet/core/theme/funet_brand_accents.dart';
import 'package:funet/core/theme/funet_color_roles.dart';
import 'package:funet/core/theme/funet_colors.dart';
import 'package:funet/core/theme/funet_icons.dart';
import 'package:funet/core/theme/funet_motion.dart';
import 'package:funet/core/theme/funet_radius.dart';
import 'package:funet/core/theme/funet_surfaces.dart';
import 'package:funet/core/widgets/funet_story_ring.dart';

/// Carte présence / Status FUNET — ratio vertical 5:7, profil chevauchant.
///
/// Utilisée pour les **Statuts** Home (ex-cartes Chat en ligne).
class FunetOnlinePresenceCard extends StatefulWidget {
  const FunetOnlinePresenceCard({
    super.key,
    required this.name,
    required this.onTap,
    this.profileUrl,
    this.coverUrl,
    this.isOnline = true,
    this.isAi = false,
    this.width = 110,
    this.semanticHint,
  });

  final String name;
  final String? profileUrl;
  final String? coverUrl;
  final bool isOnline;
  final bool isAi;
  final double width;
  final VoidCallback onTap;
  final String? semanticHint;

  /// Largeur : hauteur = 5 : 7
  static const aspectRatio = 5 / 7;

  @override
  State<FunetOnlinePresenceCard> createState() =>
      _FunetOnlinePresenceCardState();
}

class _FunetOnlinePresenceCardState extends State<FunetOnlinePresenceCard> {
  var _hovered = false;
  var _pressed = false;

  double get _cardH => widget.width / FunetOnlinePresenceCard.aspectRatio;

  double get _avatarSize => (widget.width * 0.48).clamp(44.0, 60.0);

  @override
  Widget build(BuildContext context) {
    final reduce = FunetMotion.reduce(context);
    final duration = FunetMotion.duration(context, FunetMotion.press);
    final scale = _pressed
        ? FunetMotion.pressScale
        : (_hovered && !reduce ? 1.015 : 1.0);
    final onlineLabel = widget.isOnline ? 'en ligne' : 'hors ligne';
    final label = widget.isAi
        ? 'Carte IA Jarvis, $onlineLabel. ${widget.semanticHint ?? 'Ouvrir'}'
        : 'Statut ${widget.name}, $onlineLabel. ${widget.semanticHint ?? 'Ouvrir'}';

    return Semantics(
      button: true,
      label: label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: reduce ? 1 : scale,
            duration: duration,
            curve: FunetMotion.curve(context),
            child: SizedBox(
              width: widget.width,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: widget.width,
                    height: _cardH + _avatarSize / 2,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.topCenter,
                      children: [
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: _cardH,
                          child: _CardSurface(
                            width: widget.width,
                            coverUrl: widget.coverUrl,
                            profileUrl: widget.profileUrl,
                            isAi: widget.isAi,
                            elevated: _hovered && !_pressed,
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          top: _cardH - _avatarSize / 2,
                          child: Center(
                            child: _HomeStatusProfile(
                              size: _avatarSize,
                              online: widget.isOnline,
                              child: widget.isAi
                                  ? ColoredBox(
                                      color: const Color(0xFF0A2A4A),
                                      child: Center(
                                        child: FunetIcon(
                                          FunetSymbols.autoAwesome,
                                          size: _avatarSize * 0.42,
                                          color: FunetColors.funetBlue,
                                          filled: true,
                                        ),
                                      ),
                                    )
                                  : _AvatarImage(
                                      url: widget.profileUrl,
                                      name: widget.name,
                                      size: _avatarSize,
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: widget.width,
                    child: Text(
                      widget.name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: widget.width < 105 ? 11 : 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.15,
                        color: FunetColors.white.withOpacity(0.92),
                        height: 1.15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardSurface extends StatelessWidget {
  const _CardSurface({
    required this.width,
    required this.isAi,
    required this.elevated,
    this.coverUrl,
    this.profileUrl,
  });

  final double width;
  final String? coverUrl;
  final String? profileUrl;
  final bool isAi;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(FunetRadius.m);

    return FunetStoryRing(
      borderRadius: radius,
      strokeWidth: FunetBrandAccents.storyStroke,
      child: AnimatedContainer(
        duration: FunetMotion.duration(context, FunetMotion.fast),
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(elevated ? 0.32 : 0.22),
              blurRadius: elevated ? 16 : 10,
              offset: Offset(0, elevated ? 7 : 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
            _CardBackdrop(
              coverUrl: coverUrl,
              profileUrl: profileUrl,
              isAi: isAi,
            ),
            ColoredBox(color: FunetSurfaces.pearlGlass.withOpacity(0.12)),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x00000000),
                    Color(0x55000000),
                  ],
                  stops: [0.5, 1],
                ),
              ),
            ),
            if (isAi)
              Align(
                alignment: const Alignment(0, -0.35),
                child: Icon(
                  FunetSymbols.autoAwesome,
                  size: width * 0.28,
                  color: Colors.white.withOpacity(0.88),
                ),
              ),
          ],
        ),
        ),
      ),
    );
  }
}

/// Profil du statut Home — anneau vert fin si en ligne, rien hors ligne.
///
/// N’altère pas la taille / forme / image de l’avatar.
class _HomeStatusProfile extends StatelessWidget {
  const _HomeStatusProfile({
    required this.size,
    required this.online,
    required this.child,
  });

  final double size;
  final bool online;
  final Widget child;

  static const double _stroke = 1.6;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipOval(child: child),
          if (online)
            IgnorePointer(
              child: DecoratedBox(
                key: const ValueKey('home-status-online-ring'),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: FunetColorRoles.onlineState,
                    width: _stroke,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CardBackdrop extends StatelessWidget {
  const _CardBackdrop({
    required this.isAi,
    this.coverUrl,
    this.profileUrl,
  });

  final String? coverUrl;
  final String? profileUrl;
  final bool isAi;

  @override
  Widget build(BuildContext context) {
    if (isAi) {
      return const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF061525),
              Color(0xFF0A3A6B),
              Color(0xFF00A3FF),
            ],
            stops: [0, 0.55, 1],
          ),
        ),
      );
    }

    final cover = coverUrl?.trim();
    final profile = profileUrl?.trim();
    final hasDistinctCover =
        cover != null && cover.isNotEmpty && cover != profile;

    if (hasDistinctCover) {
      return Image.network(
        cover,
        fit: BoxFit.cover,
        cacheWidth: 360,
        errorBuilder: (_, __, ___) => _FallbackGradient(profileUrl: profile),
      );
    }

    if (profile != null && profile.isNotEmpty) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            profile,
            fit: BoxFit.cover,
            cacheWidth: 360,
            errorBuilder: (_, __, ___) => const _FallbackGradient(),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: ColoredBox(color: Colors.black.withOpacity(0.22)),
          ),
        ],
      );
    }

    return const _FallbackGradient();
  }
}

class _FallbackGradient extends StatelessWidget {
  const _FallbackGradient({this.profileUrl});

  final String? profileUrl;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF12161C),
            Color(0xFF0B1220),
            Color(0xFF1A2430),
          ],
        ),
      ),
      child: profileUrl != null && profileUrl!.isNotEmpty
          ? Opacity(
              opacity: 0.35,
              child: Image.network(profileUrl!, fit: BoxFit.cover),
            )
          : null,
    );
  }
}

class _AvatarImage extends StatelessWidget {
  const _AvatarImage({
    required this.name,
    required this.size,
    this.url,
  });

  final String? url;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (url != null && url!.isNotEmpty) {
      return Image.network(
        url!,
        fit: BoxFit.cover,
        width: size,
        height: size,
        cacheWidth: (size * 2).round().clamp(80, 160),
        errorBuilder: (_, __, ___) => _Initials(name: name, size: size),
      );
    }
    return _Initials(name: name, size: size);
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';
    return ColoredBox(
      color: const Color(0xFF1A2430),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            color: FunetColors.white,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.36,
          ),
        ),
      ),
    );
  }
}
